Rails.application.config.middleware.use OmniAuth::Builder do
  provider :github,
    ENV["GITHUB_CLIENT_ID"],
    ENV["GITHUB_CLIENT_SECRET"],
    scope: "user:email"

  provider :discord,
    ENV["DISCORD_CLIENT_ID"],
    ENV["DISCORD_CLIENT_SECRET"],
    scope: "identify email"

  provider :slack_openid,
    ENV["SLACK_CLIENT_ID"],
    ENV["SLACK_CLIENT_SECRET"],
    scope: "openid,email,profile"
end

OmniAuth.config.allowed_request_methods = [ :post ]
