FactoryBot.define do
  factory :enrollment do
    association :batch
    association :student, factory: :user, role: :student
    status { :pending }
    progress { Faker::Number.between(from: 0, to: 100) }
    request_date { Time.current }
    approved_by { nil }
    approved_at { nil }
    trait :approved do
      status { :approved }
      association :approved_by, factory: :user, role: :school_admin
      approved_at { Time.current }
    end

    trait :denied do
      status { :denied }
      association :approved_by, factory: :user, role: :school_admin
      approved_at { Time.current }
    end
  end
end
