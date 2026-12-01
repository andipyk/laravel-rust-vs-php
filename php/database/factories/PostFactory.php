<?php

namespace Database\Factories;

use App\Models\Post;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<Post> */
class PostFactory extends Factory
{
    public const CATEGORIES = ['laravel', 'rust', 'react', 'devops', 'ai'];

    public function definition(): array
    {
        return [
            'title' => fake()->sentence(),
            'category' => fake()->randomElement(self::CATEGORIES),
            'body' => fake()->paragraph(),
            'published_at' => fake()->dateTimeBetween('-1 year'),
        ];
    }
}
