<?php

namespace Database\Factories;

use App\Enums\JobStatus;
use App\Models\Site;
use App\Models\WorkOrder;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<WorkOrder> */
class WorkOrderFactory extends Factory
{
    public function definition(): array
    {
        $start = fake()->dateTimeBetween('now', '+2 weeks');

        return [
            'site_id' => Site::factory(),
            'customer_id' => fn (array $job) => Site::query()->whereKey($job['site_id'])->firstOrFail()->customer_id,
            'company_id' => fn (array $job) => Site::query()->whereKey($job['site_id'])->firstOrFail()->company_id,
            'title' => fake()->sentence(3),
            'status' => JobStatus::Planned,
            'starts_at' => $start,
            'ends_at' => (clone $start)->modify('+2 hours'),
        ];
    }
}
