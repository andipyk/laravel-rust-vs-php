use laravel::db::seeder;
use laravel::model::create;

use crate::models::{Post, User};

#[seeder(default, without_events)]
pub async fn database() -> laravel::Result<()> {
    create!(User::factory() {
        name: "Test User",
        email: "test@example.com",
    })
    .await?;

    Ok(())
}

#[seeder(without_events)]
pub async fn posts() -> laravel::Result<()> {
    let started = std::time::Instant::now();

    Post::factory().count(100_000).insert().await?;

    println!("seeded 100000 posts in {} ms", started.elapsed().as_millis());

    Ok(())
}
