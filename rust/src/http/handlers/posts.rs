use laravel::inertia::{self, Page, props};
use laravel::pagination::Paginator;
use laravel::prelude::*;
use serde::Serialize;

use crate::models::Post;

#[laravel::query]
#[derive(Serialize)]
pub struct Filters {
    #[validate(one_of("laravel", "rust", "react", "devops", "ai"))]
    category: Option<String>,
}

pub async fn index(Query(filters): Query<Filters>) -> laravel::Result<Page> {
    let posts = latest(&filters).await?.appends(&filters);

    Ok(inertia::render("Posts/Index", props! { posts, filters }))
}

pub async fn api(Query(filters): Query<Filters>) -> laravel::Result<Json<Paginator<Post>>> {
    Ok(Json(latest(&filters).await?))
}

async fn latest(filters: &Filters) -> laravel::Result<Paginator<Post>> {
    Post::query()
        .filter(filters.category.as_ref().map(|category| Post::category.eq(category)))
        .order_by(Post::published_at.desc())
        .order_by(Post::id.desc())
        .paginate(25)
        .await
}
