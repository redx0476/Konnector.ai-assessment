RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
end
RSpec.configure do |config|
  config.include Warden::Test::Helpers, type: :request

  config.after(type: :request) do
    Warden.test_reset!
  end
end