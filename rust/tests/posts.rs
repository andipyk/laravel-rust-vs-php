use laravel::testing::prelude::*;

use app::models::Post;

#[laravel::test]
async fn posts_page_renders_the_latest_posts(app: Application) -> laravel::Result<()> {
    Post::factory().count(30).create().await?;

    app.get("/posts").await.assert_ok();

    Ok(())
}

#[laravel::test]
async fn posts_api_paginates_by_25(app: Application) -> laravel::Result<()> {
    Post::factory().count(30).create().await?;

    app.get("/api/posts")
        .await
        .assert_ok()
        .assert_json_path("per_page", 25)
        .assert_json_path("total", 30)
        .assert_json_path("last_page", 2);

    Ok(())
}

#[laravel::test]
async fn unknown_categories_fall_back_to_all_posts(app: Application) -> laravel::Result<()> {
    Post::factory().count(3).create().await?;

    app.get("/api/posts?category=php")
        .await
        .assert_ok()
        .assert_json_path("total", 3);

    Ok(())
}
