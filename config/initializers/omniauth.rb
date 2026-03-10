Rails.application.config.middleware.use OmniAuth::Builder do
  provider :github,
    Rails.application.credentials.dig(:github, :client_id),
    Rails.application.credentials.dig(:github, :client_secret),
    scope: "user:email"

  provider :discord,
    Rails.application.credentials.dig(:discord, :client_id),
    Rails.application.credentials.dig(:discord, :client_secret),
    scope: "identify email"

  provider :slack_openid,
    Rails.application.credentials.dig(:slack, :client_id),
    Rails.application.credentials.dig(:slack, :client_secret),
    scope: "openid,email,profile"
end

OmniAuth.config.allowed_request_methods = [ :post ]
