# frozen_string_literal: true

class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  layout -> { Views::Layouts::Application }

  before_action :check_repeats
  before_action :set_honeybadger_context

  private

  def current_user
    @current_user ||= find_user
  end
  helper_method :current_user

  def current_user=(user)
    return_path = session[:return_path]
    reset_session
    session[:return_path] = return_path
    session[:user_id] = user.id
  end
  helper_method :current_user=

  def persist_current_user
    return unless current_user.new_record?

    current_user.save!
    self.current_user = current_user
  end

  def check_repeats
    return unless current_user.persisted?

    current_user.tasks.ready_to_release.order(:release_at).each(&:release!)
  end

  def set_honeybadger_context
    Honeybadger.context(user_id: current_user.id, email: current_user.email)
  end

  def find_user
    if session[:user_id]
      User.find(session[:user_id])
    else
      User.new(account: GuestAccount.new)
    end
  end

  def require_account
    return unless current_user.guest?

    session[:return_path] = request.get? ? request.fullpath : account_path
    redirect_to(new_session_path)
  end

  def return_or_redirect_to(fallback_path, options)
    redirect_to(session.delete(:return_path) || fallback_path, options)
  end
end
