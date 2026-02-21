module LeadRating
  class Engine < ::Rails::Engine
    isolate_namespace LeadRating

    initializer "lead_rating.load_app_instance_data" do |app|
      LeadRating::Engine.load_app_instance_data
    end

    initializer "lead_rating.autoload" do |app|
      config.autoload_paths << File.expand_path("../../../app", __FILE__)
    end
  end
end
