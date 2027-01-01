class ApplicationController < ActionController::Base
  include Localized, SimulatorAddress

  helper_method :simulator_url

  stale_when_importmap_changes
end
