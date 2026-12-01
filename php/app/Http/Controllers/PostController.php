<?php

namespace App\Http\Controllers;

use App\Models\Post;
use Database\Factories\PostFactory;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Inertia\Inertia;
use Inertia\Response;

class PostController extends Controller
{
    public function index(Request $request): Response
    {
        $filters = $this->filters($request);

        return Inertia::render('posts/index', [
            'posts' => $this->latest($filters)->withQueryString(),
            'filters' => $filters,
        ]);
    }

    public function api(Request $request): JsonResponse
    {
        return response()->json($this->latest($this->filters($request)));
    }

    /** @return array{category?: string|null} */
    private function filters(Request $request): array
    {
        return $request->validate([
            'category' => ['nullable', Rule::in(PostFactory::CATEGORIES)],
        ]);
    }

    private function latest(array $filters): LengthAwarePaginator
    {
        return Post::query()
            ->when($filters['category'] ?? null, fn ($query, $category) => $query->where('category', $category))
            ->orderByDesc('published_at')
            ->orderByDesc('id')
            ->paginate(25);
    }
}
