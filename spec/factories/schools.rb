FactoryBot.define do
  factory :school do
    name { Faker::University.unique.name }
    contact_email { Faker::Internet.unique.email }
    contact_phone { Faker::PhoneNumber.cell_phone }
    address { Faker::Address.full_address }
  end
end
