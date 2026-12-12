<?php

namespace App\Policies;

use App\Models\Site;
use App\Models\User;
use Illuminate\Auth\Access\Response;

class SitePolicy
{
    use CompanyScoped;

    public function update(User $user, Site $site): Response
    {
        return $this->manage($user, $site);
    }

    public function delete(User $user, Site $site): Response
    {
        return $this->manage($user, $site);
    }
}
