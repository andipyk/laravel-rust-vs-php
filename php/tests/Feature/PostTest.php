<?php

namespace Tests\Feature;

use App\Models\Post;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PostTest extends TestCase
{
    use RefreshDatabase;

    public function test_posts_page_renders_the_latest_posts(): void
    {
        Post::factory()->count(30)->create();

        $this->get('/posts')->assertOk();
    }

    public function test_posts_api_paginates_by_25(): void
    {
        Post::factory()->count(30)->create();

        $this->getJson('/api/posts')
            ->assertOk()
            ->assertJsonPath('per_page', 25)
            ->assertJsonPath('total', 30)
            ->assertJsonPath('last_page', 2);
    }

    public function test_unknown_categories_are_rejected(): void
    {
        $this->getJson('/api/posts?category=php')->assertUnprocessable();
    }
}
