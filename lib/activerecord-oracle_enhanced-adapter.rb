# frozen_string_literal: true

if defined?(Rails)
  require "active_record/connection_adapters/oracle_enhanced/deprecator"

  module ActiveRecord
    module ConnectionAdapters
      class OracleEnhancedRailtie < ::Rails::Railtie
        initializer "oracle_enhanced.deprecator", before: :load_environment_config do |app|
          app.deprecators[:oracle_enhanced] = ActiveRecord::ConnectionAdapters::OracleEnhanced.deprecator
        end

        # Rake loads task files before the application initializes, and
        # database_tasks.rb requires active_record/base, which ran the
        # :active_record load hooks early ("loaded before application
        # initialization"). Defer it until Active Record loads; every db: task
        # runs db:load_config first, which loads it.
        rake_tasks do
          ActiveSupport.on_load(:active_record) do
            load "active_record/connection_adapters/oracle_enhanced/database_tasks.rb"
          end
        end

        ActiveSupport.on_load(:active_record) do
          require "active_record/connection_adapters/oracle_enhanced_adapter"

          ActiveRecord::ConnectionAdapters.register(
            "oracle_enhanced",
            "ActiveRecord::ConnectionAdapters::OracleEnhancedAdapter",
            "active_record/connection_adapters/oracle_enhanced_adapter"
          )
        end
      end
    end
  end
end
