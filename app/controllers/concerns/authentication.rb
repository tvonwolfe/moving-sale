# frozen_string_literal: true

# authentication module for controllers
module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :set_user
    attr_reader :current_user, :token

    helper_method :current_user, :logged_in?

    rescue_from CanCan::AccessDenied, with: :render_unauthorized_error
  end

  class ExpiredTokenError < StandardError; end

  def set_user
    token = decode_token auth_cookie
    return unless token.present? && token.valid?

    @current_user = User.find(token.uid)
  end

  def logged_in?
    current_user.present?
  end

  def authorize!
    redirect_to :root unless logged_in?
  end

  private

  def auth_cookie
    cookies['Authorization']
  end

  # @param encoded_token [String] - encoded JWT
  # @return [Token] - decoded, deserialized JWT
  def decode_token(encoded_token)
    return if encoded_token.blank?

    Token.decode(encoded_token)
  end

  def render_unauthorized_error
    render json: { error: 'Not authorized. Authorization header is missing or invalid.' }, status: :unauthorized
  end
end
