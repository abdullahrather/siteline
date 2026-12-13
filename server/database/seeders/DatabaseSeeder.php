<?php

namespace Database\Seeders;

use App\Enums\InvoiceStatus;
use App\Enums\JobStatus;
use App\Enums\QuoteStatus;
use App\Enums\Role;
use App\Enums\Unit;
use App\Models\Company;
use App\Models\Invoice;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

/** Fictional demo data: the company, its team, customers and jobs are all made up. */
class DatabaseSeeder extends Seeder
{
    private const PASSWORD = 'siteline-demo';

    public function run(): void
    {
        $company = Company::firstOrCreate(
            ['name' => 'Lindqvist Electrical'],
            [
                'country' => 'DE', 'currency' => 'EUR', 'timezone' => 'Europe/Berlin',
                'street' => 'Gneisenaustraße 44', 'postal_code' => '10961', 'city' => 'Berlin',
                'email' => 'office@lindqvist-electrical.example', 'phone' => '+49 30 5550 1234',
                'vat_id' => 'DE999999999', 'tax_number' => '11/222/33333',
                'iban' => 'DE89370400440532013000', 'bic' => 'LINDDEB1XXX', 'peppol_id' => '9930:DE999999999',
                'hourly_rate' => '68.00', 'vat_rate' => '19.00', 'payment_days' => 14,
            ],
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
            // Invoices go to the first site's address.
            [, $street, $postalCode, $city] = $addresses[0];
            $customer = $company->customers()->create([
                'name' => $name, 'email' => $email, 'street' => $street, 'postal_code' => $postalCode, 'city' => $city, 'country' => 'DE',
                // The business customer with a VAT ID, which its e-invoices carry.
                'vat_id' => $name === 'Kaya Property Management' ? 'DE123456789' : null,
                'peppol_id' => $name === 'Kaya Property Management' ? '9930:DE123456789' : null,
            ]);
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

        $materials = [
            'Replace kitchen sockets' => [['Socket outlet, white', '4', Unit::Piece], ['Installation cable 3 × 1.5 mm²', '6', Unit::Metre]],
            'Install lights in the dining room' => [['LED downlight 7 W', '6', Unit::Piece], ['Installation cable 3 × 1.5 mm²', '12.5', Unit::Metre], ['Junction box', '2', Unit::Piece]],
        ];

        /** @var array<string, WorkOrder> $done */
        $done = [];
        foreach ($jobs as [$siteIndex, $title, $day, $hour, $hours, $assignees, $status]) {
            $site = $sites[$siteIndex];
            // The hour in the company's time zone, stored in UTC like everything the API saves.
            $start = $monday->copy()->addDays($day)->setTime($hour, 0)->utc();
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
                $done[$title] = $job;
                $job->checklistItems()->update(['done' => true, 'done_changed_at' => $start->copy()->addHours($hours)]);
                $worker = $team->only($assignees)->firstOrFail();
                foreach ($materials[$title] as [$description, $quantity, $unit]) {
                    $job->materials()->forceCreate(['user_id' => $worker->id, 'description' => $description, 'quantity' => $quantity, 'unit' => $unit]);
                }
                foreach ($team->only($assignees) as $person) {
                    $job->timeEntries()->forceCreate([
                        'user_id' => $person->id,
                        'started_at' => $start,
                        'ended_at' => $start->copy()->addHours($hours)->subMinutes(10),
                    ]);
                }
            }
        }

        // What the team wrote about the finished jobs, and the bakery's signature on the first.
        $notes = [
            'Replace kitchen sockets' => "We replaced the four kitchen sockets and tested every circuit; all fine.\n\nThe cover plate in the hallway is still missing. We'll bring it on the next visit.",
            'Install lights in the dining room' => 'We fitted six LED downlights on a new circuit with two junction boxes, and set the dimmer to the lowest level the lights still run at without flicker.',
        ];
        foreach ($done as $title => $job) {
            $job->work_notes = $notes[$title];
            $job->work_notes_changed_at = $job->ends_at;
        }
        $kitchen = $done['Replace kitchen sockets'];
        Storage::put($kitchen->folder().'/signature.png', self::signature());
        $kitchen->signature_path = $kitchen->folder().'/signature.png';
        $kitchen->signed_by = 'Anna Hoffmann';
        $kitchen->signed_at = $kitchen->ends_at;
        foreach ($done as $job) {
            $job->save();
        }

        // The first job is invoiced and paid; the second waits as a draft with its materials priced.
        $prices = ['Socket outlet, white' => '8.90', 'Installation cable 3 × 1.5 mm²' => '1.20', 'LED downlight 7 W' => '24.50', 'Junction box' => '3.40'];
        foreach ($done as $title => $job) {
            $invoice = Invoice::startFor($job->fresh() ?? $job);
            foreach ($invoice->lines as $line) {
                if (isset($prices[$line->description])) {
                    $line->update(['unit_price' => $prices[$line->description]]);
                }
            }
            if ($title === 'Replace kitchen sockets') {
                $invoice->load('lines', 'company', 'customer')->issue(CarbonImmutable::now($company->timezone)->startOfDay());
                $invoice->forceFill(['status' => InvoiceStatus::Paid, 'paid_on' => $invoice->issued_on])->save();
            }
        }

        // A quote waiting for the customer's answer, and one still being written.
        $quotes = [
            [$sites[2], 'Garden lighting', true, [
                ['Garden spotlight, LED', '6', Unit::Piece, '39.90'],
                ['Outdoor cable, buried', '35', Unit::Metre, '2.80'],
                ['Installation', '6', Unit::Hour, '68.00'],
            ]],
            [$sites[6], 'Smoke alarms for Block A', false, [
                ['Smoke alarm, 10-year battery', '12', Unit::Piece, '24.90'],
                ['Fitting and testing', '3', Unit::Hour, '68.00'],
            ]],
        ];
        foreach ($quotes as [$site, $title, $sent, $lines]) {
            $quote = $company->quotes()->make(['title' => $title, 'currency' => 'EUR', 'valid_until' => $monday->copy()->addDays(30)->toDateString()]);
            $quote->status = QuoteStatus::Draft;
            $quote->customer_id = $site->customer_id;
            $quote->site_id = $site->id;
            $quote->save();
            foreach ($lines as $position => [$description, $quantity, $unit, $price]) {
                $quote->lines()->create(['position' => $position, 'description' => $description, 'quantity' => $quantity, 'unit' => $unit, 'unit_price' => $price, 'vat_rate' => '19.00']);
            }
            if ($sent) {
                $quote->send(CarbonImmutable::now($company->timezone)->startOfDay());
            }
        }
    }

    /** A handwritten-looking signature: a few joined curves, drawn on a transparent PNG. */
    private static function signature(): string
    {
        $image = imagecreatetruecolor(600, 200) ?: throw new RuntimeException('GD could not make an image.');
        imagesavealpha($image, true);
        imagefill($image, 0, 0, (int) imagecolorallocatealpha($image, 0, 0, 0, 127));
        $ink = (int) imagecolorallocate($image, 20, 30, 80);
        imagesetthickness($image, 4);
        // Loops moving to the right, as in joined-up writing, getting smaller towards the end.
        $previous = null;
        for ($t = 0.0; $t <= 46; $t += 0.05) {
            $size = 1.15 - $t / 80;
            $x = (int) round(50 + $t * 10.5 + 22 * $size * cos($t * 1.9));
            $y = (int) round(105 - 48 * $size * sin($t * 1.9) * (0.6 + 0.4 * sin($t * 0.45)) + 6 * sin($t * 0.3));
            if ($previous !== null) {
                imageline($image, $previous[0], $previous[1], $x, $y, $ink);
            }
            $previous = [$x, $y];
        }
        ob_start();
        imagepng($image);

        return (string) ob_get_clean();
    }
}
