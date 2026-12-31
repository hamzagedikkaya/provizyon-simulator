# The address in links that leave the simulator.
module SimulatorAddress
  private
    def simulator_url
      ENV["SIMULATOR_URL"].presence&.chomp("/") || request.base_url
    end
end
