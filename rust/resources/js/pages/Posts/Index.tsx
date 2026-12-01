import { Link, router } from '@inertiajs/react';

interface Post {
    id: number;
    title: string;
    category: string;
    published_at: string;
}

interface PageLink {
    url: string | null;
    label: string;
    active: boolean;
}

interface Props {
    posts: {
        data: Post[];
        links: PageLink[];
        total: number;
        from: number | null;
        to: number | null;
    };
    filters: { category?: string | null };
}

const categories = ['laravel', 'rust', 'react', 'devops', 'ai'];

export default function Index({ posts, filters }: Props) {
    const filter = (category: string) =>
        router.get('/posts', category ? { category } : {}, { preserveState: true });

    return (
        <main className="mx-auto max-w-4xl p-6 font-sans text-[#1b1b18]">
            <header className="mb-4 flex items-end justify-between gap-4">
                <div>
                    <h1 className="text-xl font-semibold">Posts</h1>
                    <p className="text-sm text-[#706f6c]">
                        Showing {posts.from ?? 0}–{posts.to ?? 0} of {posts.total.toLocaleString('en-US')}
                    </p>
                </div>
                <select
                    aria-label="Category"
                    className="rounded border border-[#e3e3e0] px-2 py-1 text-sm"
                    value={filters.category ?? ''}
                    onChange={(event) => filter(event.target.value)}
                >
                    <option value="">All categories</option>
                    {categories.map((category) => (
                        <option key={category} value={category}>
                            {category}
                        </option>
                    ))}
                </select>
            </header>

            <table className="w-full text-left text-sm">
                <thead className="border-b border-[#e3e3e0] text-[#706f6c]">
                    <tr>
                        <th className="py-2">#</th>
                        <th>Title</th>
                        <th>Category</th>
                        <th>Published</th>
                    </tr>
                </thead>
                <tbody>
                    {posts.data.map((post) => (
                        <tr key={post.id} className="border-b border-[#f0f0ee]">
                            <td className="py-2 pr-3 tabular-nums text-[#706f6c]">{post.id}</td>
                            <td className="pr-3">{post.title}</td>
                            <td className="pr-3">
                                <span className="rounded bg-[#fff2f2] px-1.5 py-0.5 text-xs text-[#F53003]">
                                    {post.category}
                                </span>
                            </td>
                            <td className="tabular-nums text-[#706f6c]">{post.published_at.slice(0, 10)}</td>
                        </tr>
                    ))}
                </tbody>
            </table>

            <nav className="mt-4 flex flex-wrap gap-1 text-sm">
                {posts.links.map((link, index) =>
                    link.url ? (
                        <Link
                            key={index}
                            href={link.url}
                            preserveState
                            className={`rounded border px-2 py-1 ${link.active ? 'border-[#F53003] text-[#F53003]' : 'border-[#e3e3e0]'}`}
                            dangerouslySetInnerHTML={{ __html: link.label }}
                        />
                    ) : (
                        <span
                            key={index}
                            className="rounded border border-transparent px-2 py-1 text-[#a1a09a]"
                            dangerouslySetInnerHTML={{ __html: link.label }}
                        />
                    ),
                )}
            </nav>
        </main>
    );
}
