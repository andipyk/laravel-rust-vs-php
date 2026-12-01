<?php

namespace Database\Seeders;

use App\Models\Post;
use Illuminate\Database\Seeder;

class PostSeeder extends Seeder
{
    public function run(): void
    {
        $started = hrtime(true);
        $now = now();

        foreach (range(1, 100) as $batch) {
            Post::insert(
                Post::factory()->count(1000)->make()
                    ->map(fn (Post $post) => [...$post->getAttributes(), 'created_at' => $now, 'updated_at' => $now])
                    ->all()
            );
        }

        $this->command->info('seeded 100000 posts in '.intdiv(hrtime(true) - $started, 1_000_000).' ms');
    }
}
