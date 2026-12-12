<?php

namespace Database\Seeders;

use App\Enums\JobStatus;
use App\Enums\Role;
use App\Models\Company;
use App\Models\Site;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;

/** Fictional demo data: the company, its team, customers and jobs are all made up. */
class DatabaseSeeder extends Seeder
{
    private const PASSWORD = 'siteline-demo';

    public function run(): void
    {
        $company = Company::firstOrCreate(
            ['name' => 'Lindqvist Electrical'],
            ['country' => 'DE', 'currency' => 'EUR', 'timezone' => 'Europe/Berlin'],
        );

        $team = collect([
            ['owner@example.com', 'Mara Lindqvist', Role::Owner],
            ['office@example.com', 'Jonas Weber', Role::Office],
            ['worker@example.com', 'Leo Brandt', Role::Worker],
            ['worker2@example.com', 'Aylin Kaya', Role::Worker],
        ])->mapWithKeys(fn (array $member) => [$member[0] => User::updateOrCreate(
            ['email' => $member[0]],
            ['company_id' => $company->id, 'name' => $member[1], 'role' => $member[2], 'password' => self::PASSWORD],
        )]);

        if ($company->customers()->exists()) {
            return;
        }

        $customers = [
            ['Hoffmann Bakery', 'orders@hoffmann-bakery.example', [['Main shop', 'Lindenstraße 12', '10969', 'Berlin', 52.5045, 13.3980], ['Warehouse', 'Am Speicher 3', '12435', 'Berlin', 52.4930, 13.4600]]],
            ['Greta Schulz', 'greta.schulz@example.com', [[null, 'Birkenweg 7', '14167', 'Berlin', 52.4270, 13.2600]]],
            ['Café Nordlicht', 'hallo@cafe-nordlicht.example', [[null, 'Oranienstraße 88', '10999', 'Berlin', 52.5010, 13.4190]]],
            ['Peter and Ines Wolf', 'wolf.family@example.com', [[null, 'Kastanienallee 41', '10435', 'Berlin', 52.5375, 13.4100]]],
            ['Spree Dental Practice', 'praxis@spree-dental.example', [[null, 'Friedrichstraße 150', '10117', 'Berlin', 52.5180, 13.3885]]],
            ['Kaya Property Management', 'service@kaya-properties.example', [['Block A', 'Weserstraße 20', '12047', 'Berlin', 52.4880, 13.4330], ['Block B', 'Weserstraße 24', '12047', 'Berlin', 52.4877, 13.4340]]],
        ];

        /** @var Collection<int, Site> $sites */
        $sites = collect();
        foreach ($customers as [$name, $email, $addresses]) {
            $customer = $company->customers()->create(['name' => $name, 'email' => $email]);
            // Coordinates are set here, so seeding needs no geocoder.
            foreach ($addresses as [$siteName, $street, $postalCode, $city, $latitude, $longitude]) {
                $site = $customer->sites()->make(['name' => $siteName, 'street' => $street, 'postal_code' => $postalCode, 'city' => $city, 'country' => 'DE']);
                $site->company_id = $company->id;
                $site->latitude = $latitude;
                $site->longitude = $longitude;
                $site->save();
                $sites->push($site);
            }
        }

        $monday = Carbon::now($company->timezone)->startOfWeek();
        $jobs = [
            [0, 'Replace kitchen sockets', 0, 8, 2, ['worker@example.com'], JobStatus::Done],
            [2, 'Install lights in the dining room', 0, 13, 3, ['worker@example.com', 'worker2@example.com'], JobStatus::Done],
            [3, 'Fault: oven keeps tripping the fuse', 1, 9, 2, ['worker2@example.com'], JobStatus::InProgress],
            [6, 'Annual safety check, stairwell', 1, 14, 4, ['worker@example.com'], JobStatus::Planned],
            [5, 'Wire the new treatment room', 2, 8, 6, ['worker@example.com', 'worker2@example.com'], JobStatus::Planned],
            [1, 'Warehouse cold room: new circuit', 3, 10, 5, ['worker2@example.com'], JobStatus::Planned],
            [4, 'Wallbox for an electric car', 4, 9, 4, ['worker@example.com'], JobStatus::Planned],
            [7, 'Doorbell and intercom, Block B', 7, 9, 3, ['worker2@example.com'], JobStatus::Planned],
            [0, 'Emergency lighting test', 8, 7, 2, ['worker@example.com'], JobStatus::Planned],
            [2, 'Quote visit: garden lighting', 9, 16, 1, [], JobStatus::Planned],
        ];

        $checklists = [
            'Replace kitchen sockets' => ['Switch off the circuit', 'Replace four sockets', 'Test with the socket tester'],
            'Fault: oven keeps tripping the fuse' => ['Measure insulation resistance', 'Check the oven connection', 'Replace the breaker if faulty'],
            'Wallbox for an electric car' => ['Check the main fuse rating', 'Mount the wallbox', 'Fit the RCD', 'Commission and test'],
        ];

        foreach ($jobs as [$siteIndex, $title, $day, $hour, $hours, $assignees, $status]) {
            $site = $sites[$siteIndex];
            $start = $monday->copy()->addDays($day)->setTime($hour, 0);
            $job = $company->workOrders()->make([
                'title' => $title,
                'status' => $status,
                'starts_at' => $start,
                'ends_at' => $start->copy()->addHours($hours),
            ]);
            $job->customer_id = $site->customer_id;
            $job->site_id = $site->id;
            $job->save();
            $job->assignees()->sync($team->only($assignees)->pluck('id'));
            $job->replaceChecklist(array_map(fn ($label) => ['label' => $label], $checklists[$title] ?? []));

            // Finished jobs come with everything ticked off and the time the team spent.
            if ($status === JobStatus::Done) {
                $job->checklistItems()->update(['done' => true, 'done_changed_at' => $start->copy()->addHours($hours)]);
                foreach ($team->only($assignees) as $person) {
                    $job->timeEntries()->forceCreate([
                        'user_id' => $person->id,
                        'started_at' => $start,
                        'ended_at' => $start->copy()->addHours($hours)->subMinutes(10),
                    ]);
                }
            }
        }
    }
}
