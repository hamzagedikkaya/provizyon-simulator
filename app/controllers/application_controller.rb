class ApplicationController < ActionController::Base
  include SimulatorAddress

  helper_method :simulator_url

  stale_when_importmap_changes
end
