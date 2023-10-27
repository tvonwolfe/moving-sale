# frozen_string_literal: true

module Authentication
  # represents a user's JWT, used for authenticating requests where required
  class Token
    include ActiveModel::Model
    include Rails.application.routes.url_helpers

    validates :iat, :exp, :iss, :uid, presence: true
    validate :issued_in_past
    validate :user_id_exists

    attr_reader :iat, :exp, :iss, :uid, :opts

    class << self
      # @param user [User]
      # @param expiration [DateTime]
      # @param opts [Hash]
      def generate(user:, expiration: 3.months.from_now, **opts)
        new(uid: user.id, iat: Time.current, exp: expiration, **opts)
      end

      def decode(token)
        payload = JWT.decode(token, secret).first.deep_symbolize_keys
        new(
          uid: payload.delete(:uid),
          iat: Time.at(payload.delete(:iat)).utc,
          exp: Time.at(payload.delete(:exp)).utc,
          iss: payload.delete(:iss),
          **payload
        )
      rescue JWT::ExpiredSignature => e
        raise ExpiredTokenError, e.message
      end

      def secret
        Rails.application.secret_key_base
      end
    end

    def initialize(**args)
      @uid = args.delete(:uid)
      @exp = args.delete(:exp)
      @iat = args.delete(:iat) || Time.current
      @iss = args.delete(:iss) || issuer
      @opts = args # whatever's left
    end

    def encode!
      token = JWT.encode(payload, self.class.secret)
      destroy_instance_variables!

      token
    end

    def to_cookie!
      {
        expires: exp,
        value: encode!
      }
    end

    def expired?
      Time.current > exp
    end

    private

    attr_writer :iat, :exp, :iss, :uid, :opts

    def payload
      {
        uid:,
        iat: iat.to_i,
        exp: exp.to_i,
        iss:
      }.merge(opts).with_indifferent_access
    end

    def destroy_instance_variables!
      instance_variables.each { |iv| instance_variable_set(iv, nil) }
    end

    def issuer
      root_url
    end

    def issued_in_past
      return if iat <= Time.current

      errors.add(:iat, 'must have been issued in the past')
    end

    def user_id_exists
      return if User.exists?(id: uid)

      errors.add(:uid, 'must belong to an existing user')
    end
  end
end
