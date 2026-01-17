class TokenService
    def self.generate_token(user_id)
        encryptor.encrypt_and_sign(user_id.to_s)
    end

    def self.validate_token(token)
        user_id = encryptor.decrypt_and_verify(token)
        user_id.to_i
        rescue ActiveSupport::MessageEncryptor::InvalidMessage
            nil
    end

    private
   def self.encryptor
    @encryptor ||= ActiveSupport::MessageEncryptor.new(
        Rails.application.credentials.secret_key_base[0..31]
    )
end
end
