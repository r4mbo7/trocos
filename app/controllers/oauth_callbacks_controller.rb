class OauthCallbacksController < ApplicationController
  skip_before_action :require_authentication

  def create
    auth = request.env["omniauth.auth"]
    identity = Identity.find_or_initialize_by(provider: auth.provider, uid: auth.uid)

    if identity.user.nil?
      user = User.find_by(email_address: auth.info.email)
      user ||= User.create!(
        email_address: auth.info.email,
        name: auth.info.name || auth.info.email.split("@").first,
        password: SecureRandom.hex(32)
      )
      identity.user = user
    end

    identity.update!(email: auth.info.email, name: auth.info.name)

    start_new_session_for(identity.user)
    redirect_to root_path, notice: "Signed in with #{auth.provider.capitalize}"
  end

  def failure
    redirect_to new_session_path, alert: "Authentication failed: #{params[:message]}"
  end
end
