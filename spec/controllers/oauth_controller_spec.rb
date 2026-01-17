require "rails_helper"

RSpec.describe OauthController, type: :controller do
  describe 'GET #twitch' do
    let(:oauth_code)     { 'fake_oauth_code12345' }
    let(:access_token)  { 'fake_access_token12345' }
    let(:refresh_token) { 'fake_refresh_token12345' }
    let(:expires_in)    { 3600 }

    let(:twitch_user_data) do
      {
        'data' => [
          {
            'id' => '123456789',
            'login' => 'testuser',
            'display_name' => 'TestUser',
            'type' => '',
            'broadcaster_type' => '',
            'description' => 'Test user description',
            'profile_image_url' =>
              'https://static-cdn.jtvnw.net/jtv_user_pictures/testuser-profile_image-300x300.png',
            'offline_image_url' => '',
            'view_count' => 0,
            'created_at' => '2023-01-01T00:00:00Z'
          }
        ]
      }
    end

    let(:token_response_body) do
      {
        access_token: access_token,
        refresh_token: refresh_token,
        expires_in: expires_in,
        token_type: 'bearer',
        scope: [ 'user:read:email' ]
      }.to_json
    end

    let(:user_response_body) { twitch_user_data.to_json }

    before do
      # Mock the token exchange HTTP call
      allow(HTTP).to receive(:post).with(
        'https://id.twitch.tv/oauth2/token',
        form: {
          client_id: Rails.application.credentials.dig(:twitch, :client_id),
          client_secret: Rails.application.credentials.dig(:twitch, :client_secret),
          code: oauth_code,
          grant_type: 'authorization_code',
          redirect_uri: Rails.application.credentials.dig(:twitch, :redirect_uri)
        }
      ).and_return(
        double(body: token_response_body)
      )

      # Mock the user info HTTP call
      allow(HTTP).to receive(:get).with(
        'https://api.twitch.tv/helix/users',
        headers: {
          'Authorization' => "Bearer #{access_token}",
          'Client-ID' => Rails.application.credentials.dig(:twitch, :client_id)
        }
      ).and_return(
        double(body: user_response_body)
      )
    end

    context 'when OAuth flow is successful' do
      it 'creates a new user with encrypted tokens' do
        expect {
          get :twitch, params: { code: oauth_code }
        }.to change(User, :count).by(1)

        user = User.last

        expect(user.oauth_provider_id).to eq('123456789')
        expect(user.display_name).to eq('TestUser')
        expect(user.profile_image_url).to eq(
          'https://static-cdn.jtvnw.net/jtv_user_pictures/testuser-profile_image-300x300.png'
        )

        # Verify tokens are encrypted in database but accessible via model
        expect(user.oauth_access_token).to eq(access_token)
        expect(user.oauth_refresh_token).to eq(refresh_token)

        # Check that raw database values are encrypted
        raw_user = User.connection.execute(
          "SELECT oauth_access_token, oauth_refresh_token FROM users WHERE id = #{user.id}"
        ).first

        expect(raw_user['oauth_access_token']).not_to eq(access_token)
        expect(raw_user['oauth_refresh_token']).not_to eq(refresh_token)
        expect(raw_user['oauth_access_token']).to include('--') # Encrypted data structure
      end
    end
  end
end
