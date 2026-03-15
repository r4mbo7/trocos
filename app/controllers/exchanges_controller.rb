class ExchangesController < ApplicationController
  before_action :set_exchange, only: [ :confirm, :cancel ]

  def index
    @exchanges = Exchange.involving(current_user).includes(:provider, :receiver, :listing).recent
  end

  def new
    @exchange = Exchange.new
    @members = User.active.where.not(id: current_user.id).order(:name)
  end

  def create
    @exchange = Exchange.new(exchange_params)
    @exchange.created_by = current_user

    # Set initiator's confirmation implicitly
    if current_user.id == @exchange.provider_id
      @exchange.status = :provider_confirmed
      @exchange.confirmed_by_provider_at = Time.current
    elsif current_user.id == @exchange.receiver_id
      @exchange.status = :receiver_confirmed
      @exchange.confirmed_by_receiver_at = Time.current
    end

    if @exchange.save
      ExchangeNotificationJob.perform_later(@exchange)
      redirect_to exchanges_path, notice: t("exchanges.create.success")
    else
      @members = User.active.where.not(id: current_user.id).order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def confirm
    if @exchange.needs_confirmation_from?(current_user)
      @exchange.confirm_by(current_user)
      if @exchange.completed?
        ExchangeMailer.completed(@exchange, @exchange.provider).deliver_later
        ExchangeMailer.completed(@exchange, @exchange.receiver).deliver_later
        redirect_to exchanges_path, notice: t("exchanges.confirm.completed")
      else
        redirect_to exchanges_path, notice: t("exchanges.confirm.confirmed")
      end
    else
      redirect_to exchanges_path, alert: t("exchanges.confirm.not_authorized")
    end
  end

  def cancel
    if @exchange.completed? || @exchange.cancelled?
      redirect_to exchanges_path, alert: t("exchanges.cancel.not_allowed")
    else
      @exchange.cancel_by(current_user)
      redirect_to exchanges_path, notice: t("exchanges.cancel.success")
    end
  rescue RuntimeError => e
    redirect_to exchanges_path, alert: e.message
  end

  private

  def set_exchange
    @exchange = Exchange.involving(current_user).find(params[:id])
  end

  def current_user
    Current.session.user
  end

  def exchange_params
    params.require(:exchange).permit(:provider_id, :receiver_id, :listing_id, :minutes, :description)
  end
end
