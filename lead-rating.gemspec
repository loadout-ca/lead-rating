require_relative "lib/lead_rating/version"

Gem::Specification.new do |spec|
  spec.name        = "lead-rating"
  spec.version     = LeadRating::VERSION
  spec.authors     = ["Jonny Dalgleish"]
  spec.email       = ["jonny@loadout.ca"]
  spec.homepage    = "https://github.com/loadout-ca/lead-rating"
  spec.summary     = "Temperature-based lead rating system for Rails"
  spec.description = "A drop-in Rails plugin for managing sales leads with temperature-based ratings, archive functionality, and admin UI for rapid lead qualification."
  spec.license     = "MIT"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "rails", ">= 8.0"
  spec.add_development_dependency "sqlite3", "~> 1.4"
end
