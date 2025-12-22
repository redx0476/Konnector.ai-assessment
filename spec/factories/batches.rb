FactoryBot.define do
  factory :batch do
    association :course
    sequence(:name) { |n| "#{Faker::Educator.campus} #{n}" }
    start_date { Date.today }
    end_date { Date.today + Faker::Number.between(from: 5, to: 60).days }
    max_students { Faker::Number.between(from: 1, to: 30) }
  end
end
