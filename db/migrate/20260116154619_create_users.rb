class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :type
      t.string :oauth_provider_id
      t.string :oauth_access_token
      t.string :oauth_refresh_token
      t.integer :oauth_refresh_token_expiration
      t.string :display_name
      t.string :profile_image_url
      t.timestamps
    end
  end
end
