class OauthController < ApplicationController
    def twitch
        code = params["code"]

        response = HTTP.post("https://id.twitch.tv/oauth2/token",
        form: {
            client_id: Rails.application.credentials.dig(:twitch, :client_id),
            client_secret: Rails.application.credentials.dig(:twitch, :client_secret),
            code: code,
            grant_type: "authorization_code",
            redirect_uri: Rails.application.credentials.dig(:twitch, :redirect_uri)
        })

        token_data = JSON.parse(response.body.to_s)

        access_token = token_data["access_token"]

        user_info = get_twitch_user_info(access_token)

        user = User.find_or_initialize_by(oauth_provider_id: user_info["data"][0]["id"])

        user.oauth_access_token = access_token,
        user.oauth_refresh_token = token_data["refresh_token"],
        user.oauth_refresh_token_expiration = Time.now + token_data["expires_in"].seconds,
        user.oauth_provider_id = user_info["data"][0]["id"],
        user.display_name = user_info["data"][0]["display_name"],
        user.profile_image_url = user_info["data"][0]["profile_image_url"]
        user.save!

        token = TokenService.generate_token(user.id)



        render json: { token: token, display_name: user.display_name, profile_image_url: user.profile_image_url }
    end

    private
    def get_twitch_user_info(access_token)
        response = HTTP.get("https://api.twitch.tv/helix/users", headers: {
            "Authorization" => "Bearer #{access_token}",
            "Client-ID" => Rails.application.credentials.dig(:twitch, :client_id)
        })

        JSON.parse(response.body.to_s)
    end
end
