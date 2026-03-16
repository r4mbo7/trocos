class ManifestoController < ApplicationController
  allow_unauthenticated_access

  def show
    I18n.locale = params[:locale]
  end
end
