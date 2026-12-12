<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\CompanyResource;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

/** Sign-in for the apps: each device gets its own token, named after the device. */
class AuthController extends Controller
{
    public function login(Request $request): JsonResponse
    {
        $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
            'device_name' => ['required', 'string', 'max:100'],
        ]);

        $user = User::where('email', $request->string('email')->value())->first();

        if (! $user || ! Hash::check($request->string('password')->value(), $user->password)) {
            throw ValidationException::withMessages(['email' => __('auth.failed')]);
        }

        return response()->json([
            'token' => $user->createToken($request->string('device_name')->value())->plainTextToken,
            'user' => $this->present($user),
        ]);
    }

    public function me(#[CurrentUser] User $user): JsonResponse
    {
        return response()->json(['user' => $this->present($user)]);
    }

    /** Signs out this device only; other devices stay signed in. */
    public function logout(#[CurrentUser] User $user): Response
    {
        $user->currentAccessToken()->delete();

        return response()->noContent();
    }

    /** @return array<string, mixed> */
    private function present(User $user): array
    {
        /** @var array<string, mixed> $fields */
        $fields = (new UserResource($user))->resolve();

        return [
            ...$fields,
            'company' => (new CompanyResource($user->company))->resolve(),
        ];
    }
}
