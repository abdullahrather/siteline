<?php

use App\Enums\Role;
use App\Models\User;

it('lists the company\'s team by name for owners and the office', function (Role $role) {
    $member = member($role);
    User::factory()->role(Role::Worker)->create(['company_id' => $member->company_id, 'name' => 'Aylin']);
    User::factory()->create(['name' => 'Another company\'s worker']);

    $this->getJson('/api/team')
        ->assertOk()
        ->assertJsonPath('data.*.name', collect(['Aylin', $member->name])->sort()->values()->all())
        ->assertJsonPath('data.0.role', fn ($role) => in_array($role, ['owner', 'office', 'worker']));
})->with([Role::Owner, Role::Office]);

it('keeps the team list away from workers', function () {
    member(Role::Worker);

    $this->getJson('/api/team')->assertForbidden();
});
