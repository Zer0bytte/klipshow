class User < ApplicationRecord
    encrypts :oauth_access_token, :oauth_refresh_token
end
