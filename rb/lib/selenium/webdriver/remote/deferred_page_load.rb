# frozen_string_literal: true

# Licensed to the Software Freedom Conservancy (SFC) under one
# or more contributor license agreements.  See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership.  The SFC licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License.  You may obtain a copy of the License at
#
#   http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied.  See the License for the
# specific language governing permissions and limitations
# under the License.

module Selenium
  module WebDriver
    module Remote
      #
      # Waits for the page to load after the classic commands that navigate, for a remote end that was sent
      # pageLoadStrategy none in place of the user's strategy.
      #
      # @api private
      #

      module DeferredPageLoad
        DEFAULT_PAGE_LOAD_TIMEOUT = 300

        def get(url)
          return super if same_document?(url)

          navigation_tracker.await(current_window, page_load_timeout, always_navigates: true) { super }
        end

        def refresh
          navigation_tracker.await(current_window, page_load_timeout, always_navigates: true) { super }
        end

        def click_element(element)
          navigation_tracker.await(current_window, page_load_timeout) { super }
        end

        def go_back
          navigation_tracker.await_traversal(current_window, page_load_timeout) { super }
        end

        def go_forward
          navigation_tracker.await_traversal(current_window, page_load_timeout) { super }
        end

        def switch_to_window(name)
          super.tap { @current_window = name }
        end

        def timeouts=(timeouts)
          super.tap do
            page_load = timeouts['pageLoad'] || timeouts[:pageLoad]
            @page_load_timeout = page_load / 1000.0 if page_load
          end
        end

        private

        # A fragment navigation starts no navigation to wait for
        def same_document?(url)
          target = URI(url)
          return false unless target.fragment

          current = URI(self.url)
          [target, current].each { |uri| uri.fragment = nil }
          target == current
        rescue URI::Error
          false
        end

        def current_window
          @current_window ||= window_handle
        end

        def navigation_tracker
          @navigation_tracker ||= Navigation::Tracker.new(self, capabilities[:page_load_strategy])
        end

        def page_load_timeout
          @page_load_timeout ||= begin
            timeout = capabilities.page_load_timeout
            timeout ? timeout / 1000.0 : DEFAULT_PAGE_LOAD_TIMEOUT
          end
        end
      end # DeferredPageLoad
    end # Remote
  end # WebDriver
end # Selenium
