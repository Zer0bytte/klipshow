Rails.application.routes.draw do
  get "oauth/twitch", to: "oauth#twitch"
end
