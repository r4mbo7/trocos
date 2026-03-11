class OauthCallbacksController < ApplicationController
  skip_before_action :require_authentication

  def create
    auth = request.env["omniauth.auth"]
    identity = Identity.find_or_initialize_by(provider: auth.provider, uid: auth.uid)

    if identity.user.nil?
      email_verified = auth.info.email_verified || auth.provider == "github"
      user = User.find_by(email_address: auth.info.email) if email_verified
      user ||= User.create!(
        email_address: auth.info.email,
        name: auth.info.name || auth.info.email.split("@").first,
        password: SecureRandom.hex(32)
      )
      identity.user = user
    end

    identity.update!(email: auth.info.email, name: auth.info.name)

    if identity.user.deactivated?
      redirect_to new_session_path, alert: "Your account has been deactivated."
      return
    end

    start_new_session_for(identity.user)
    redirect_to root_path, notice: "Signed in with #{auth.provider.capitalize}"
  end

  def failure
    redirect_to new_session_path, alert: "Authentication failed: #{params[:message]}"
  end
end
