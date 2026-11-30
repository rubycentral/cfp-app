# Chrome 158 rejects the '*' origin that Capybara 3.40.0's ChromeDriver#reset!
# passes to the DevTools command Storage.clearDataForOrigin, so every JS example
# errors in teardown with "invalid argument: * is not a valid URL" and leaves its
# cookies and web storage behind for the next example.
# Fixed upstream by https://github.com/teamcapybara/capybara/pull/2868 but not
# yet released; drop this file once the Gemfile has a Capybara newer than 3.40.0.
if Gem.loaded_specs['capybara'].version <= Gem::Version.new('3.40.0')
  module CapybaraChromeResetForChrome158
    def reset!
      origin = reset_origin
      super
    rescue Selenium::WebDriver::Error::InvalidArgumentError => e
      raise unless e.message.include?('is not a valid URL')

      execute_cdp('Network.clearBrowserCookies')
      execute_cdp('Storage.clearDataForOrigin', origin: origin, storageTypes: 'local_storage') if origin
    end

    private

    def reset_origin
      return unless @browser

      uri = URI.parse(current_url.to_s)
      "#{uri.scheme}://#{uri.host}:#{uri.port}" if uri.host && uri.scheme&.start_with?('http')
    rescue URI::InvalidURIError
      nil
    end
  end

  Capybara::Selenium::Driver::ChromeDriver.prepend CapybaraChromeResetForChrome158
end
