# frozen_string_literal: true

module Admin
  class AuthController < ApplicationController
    before_action :set_authenticating_user, only: :login
    skip_before_action :set_user, only: :login

    def show
      if logged_in?
        redirect_to :root
      else
        render 'login'
      end
    end

    def login
      if @user&.authenticate(login_params.fetch(:password))
        token = @user.generate_auth_token
        cookies['Authorization'] = token.to_cookie!

        redirect_to :root
      else
        render json: { error: 'Invalid username or password.' }, status: :bad_request
      end
    end

    def logout
      cookies.delete('Authorization')
      redirect_to :root
    end

    private

    def set_authenticating_user
      @user = User.find_by(email: params[:email])
    end

    def login_params
      params.permit(:email, :password)
    end
  end
end
