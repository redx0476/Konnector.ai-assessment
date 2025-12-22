FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    password { "password123" }
    role { :student }
    school { nil }

    trait :admin do
      role { :admin }
    end

    trait :school_admin do
      role { :school_admin }
      association :school
    end

    trait :student do
      role { :student }
    end
  end
end
