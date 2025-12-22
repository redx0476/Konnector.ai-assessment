FactoryBot.define do
  factory :course do
    association :school
    name { Faker::Educator.course_name }
    description { Faker::Lorem.paragraph }
    duration_weeks { Faker::Number.between(from: 1, to: 52) }
  end
end
