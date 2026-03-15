class ProfilesController < ApplicationController
  before_action :set_user

  def edit
  end

  def update
    if @user.update(profile_params)
      redirect_to edit_profile_path, notice: t("profiles.update.success")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.sessions.destroy_all
    @user.update!(active: false)
    cookies.delete(:session_id)
    redirect_to root_path, notice: t("profiles.destroy.success")
  end

  private

  def set_user
    @user = Current.user
  end

  def profile_params
    permitted = params.require(:user).permit(:name, :email_address, :password, :password_confirmation, :locale, :bio, :external_profile_url, :theme)
    permitted.delete(:password) if permitted[:password].blank?
    permitted.delete(:password_confirmation) if permitted[:password].blank?
    permitted
  end
end
