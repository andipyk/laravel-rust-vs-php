use laravel::db::AnyTransaction;

pub async fn migrate(tx: &mut AnyTransaction<'_>) -> laravel::Result<()> {
    tx.schema()
        .create("posts", |table| {
            table.id();
            table.string("title");
            table.string("category").index();
            table.text("body");
            table.timestamp("published_at");
            table.timestamps();

            table.index(["published_at", "id"]);
        })
        .await
}
