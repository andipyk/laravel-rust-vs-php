use laravel::model::{Faker, IntoCreate, create, factory, model};
use laravel::time::{Timestamp, ToSpan};

#[model]
pub struct Post {
    pub id: i64,
    pub title: String,
    pub category: String,
    pub body: String,
    pub published_at: Timestamp,
    pub created_at: Timestamp,
    pub updated_at: Timestamp,
}

const CATEGORIES: [&str; 5] = ["laravel", "rust", "react", "devops", "ai"];

#[factory(Post)]
pub struct PostFactory;

impl PostFactory {
    fn definition(fake: &mut Faker) -> impl IntoCreate<Post> {
        create!(Post {
            title: fake.sentence(),
            category: *fake.pick(&CATEGORIES),
            body: fake.paragraph(),
            published_at: fake.past(365.days()),
        })
    }
}
