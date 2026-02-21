# Lead Rating Usage Guide

Complete guide to using the Lead Rating plugin in your Rails application.

## Table of Contents

1. [Installation](#installation)
2. [Basic Configuration](#basic-configuration)
3. [Adding to Existing Rails App](#adding-to-existing-rails-app)
4. [Working with Leads](#working-with-leads)
5. [Filtering & Searching](#filtering--searching)
6. [Temperature Ratings](#temperature-ratings)
7. [Integration Examples](#integration-examples)
8. [Customization](#customization)

## Installation

### Step 1: Add to Gemfile

```ruby
gem 'lead-rating', github: 'loadout-ca/lead-rating'
```

### Step 2: Bundle Install

```bash
bundle install
```

### Step 3: Copy & Run Migrations

```bash
bin/rails lead_rating:install:migrations
bin/rails db:migrate
```

### Step 4: Mount the Engine

In your `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  # ... existing routes

  # Mount Lead Rating at /leads path
  mount LeadRating::Engine => '/leads'

  # Or at a different path:
  # mount LeadRating::Engine => '/admin/leads'
end
```

### Step 5: Include Styles

In your `app/assets/stylesheets/application.css`:

```css
/*
 *= require lead_rating
 */
@import 'lead_rating';
```

## Basic Configuration

### Access Control

Protect your leads behind authentication:

```ruby
# config/routes.rb
authenticate :user do
  mount LeadRating::Engine => '/leads'
end
```

Or use Pundit/CanCanCan:

```ruby
# config/routes.rb
mount LeadRating::Engine => '/leads' do
  constraints ->(request) { current_user.admin? } do
    # ... routes
  end
end
```

### Database Connection

By default, Lead Rating uses your app's primary database. To use a separate database:

```ruby
# app/models/lead_rating/lead.rb
class LeadRating::Lead < ApplicationRecord
  self.abstract_class = true
  
  # Connect to different database
  establish_connection :lead_db
end
```

## Adding to Existing Rails App

### Option 1: Fresh Install (Recommended)

If migrating an existing leads table, create a migration:

```ruby
# db/migrate/[timestamp]_migrate_leads_to_lead_rating.rb
class MigrateLeadsToLeadRating < ActiveRecord::Migration[8.0]
  def change
    # Copy existing lead data
    execute <<-SQL
      INSERT INTO lead_rating_leads (
        company_name, contact_name, contact_email, created_at, updated_at
      )
      SELECT company_name, contact_name, contact_email, created_at, updated_at
      FROM leads
    SQL

    # Optional: rename old table
    rename_table :leads, :leads_legacy
  end
end
```

Run the migration:

```bash
bin/rails db:migrate
```

### Option 2: Run Parallel

Keep both systems running during transition:

```ruby
# config/routes.rb
# New system
authenticate :user do
  mount LeadRating::Engine => '/app/leads'
end

# Old system (legacy)
authenticate :user do
  resources :leads  # Your old routes
end
```

## Working with Leads

### Creating Leads Programmatically

```ruby
# Simple creation
lead = LeadRating::Lead.create!(
  company_name: "Acme Corp",
  contact_name: "John Doe",
  contact_email: "john@acme.com"
)

# With all fields
lead = LeadRating::Lead.create!(
  company_name: "TechStart Inc",
  industry: "SaaS",
  website: "https://techstart.example.com",
  location: "San Francisco, CA",
  country: "USA",
  contact_name: "Jane Smith",
  contact_title: "CTO",
  contact_email: "jane@techstart.example.com",
  contact_phone: "+1-555-123-4567",
  contact_linkedin: "https://linkedin.com/in/janesmith",
  status: "new",
  temperature: "cool",
  source: "LinkedIn",
  notes: "Inbound inquiry during webinar",
  user_id: current_user.id
)
```

### Reading Lead Data

```ruby
lead = LeadRating::Lead.find(123)

# Basic info
lead.company_name     # => "Acme Corp"
lead.contact_email    # => "john@acme.com"

# Status & Temperature
lead.status           # => "new"
lead.temperature      # => "warm"
lead.temperature?     # => "warm"  (getter method)

# Emoji & styling
lead.temperature_emoji     # => "☀️"
lead.temperature_badge_class # => "bg-orange-200 text-orange-900"

# Metadata
lead.archived?        # => false
lead.created_at       # => 2025-02-21 10:30:00 UTC
lead.contacted_at     # => nil
```

### Updating Leads

```ruby
# Update attributes
lead.update(
  status: "contacted",
  contacted_at: Time.current,
  temperature: "warm"
)

# Update single attribute
lead.update_column :temperature, "hot"

# Batch update
LeadRating::Lead.where(status: "new").update_all(
  status: "contacted",
  contacted_at: Time.current
)
```

### Deleting Leads

```ruby
# Soft delete (archive)
lead.archive!
lead.unarchive!

# Hard delete
lead.destroy
```

## Filtering & Searching

### By Temperature

```ruby
# Temperature enum methods
LeadRating::Lead.temperature_hot       # All hot leads
LeadRating::Lead.temperature_warm      # All warm leads
LeadRating::Lead.temperature_cool      # All cool leads
LeadRating::Lead.temperature_cold      # All cold leads
LeadRating::Lead.temperature_ice_cold  # All ice cold leads

# Check individual lead
lead.temperature_hot?  # => true
lead.temperature_warm? # => false
```

### By Status

```ruby
# Status enum methods
LeadRating::Lead.status_new         # => All new leads
LeadRating::Lead.status_contacted   # => All contacted leads
LeadRating::Lead.status_responded   # => All responded leads
LeadRating::Lead.status_qualified   # => All qualified leads
LeadRating::Lead.status_lost        # => All lost leads

# Check individual lead
lead.status_qualified?  # => true
```

### By Archive Status

```ruby
LeadRating::Lead.active       # => All non-archived leads
LeadRating::Lead.archived     # => All archived leads

lead.archived?  # => true/false
```

### Search

```ruby
# Search by company name, email, or contact name
LeadRating::Lead.search("acme")
LeadRating::Lead.search("john@acme.com")
LeadRating::Lead.search("John")

# Case-insensitive partial match
LeadRating::Lead.search("ACME")  # Still finds "Acme Corp"
```

### Combined Filters

```ruby
# All hot leads that are not archived
LeadRating::Lead
  .temperature_hot
  .active
  .recent

# Contacted leads who haven't responded yet
LeadRating::Lead
  .status_contacted
  .where(responded_at: nil)
  .order(:contacted_at)

# Search + filter
LeadRating::Lead
  .search("tech")
  .where(status: "qualified")
  .temperature_hot
```

### Scopes

```ruby
# Combine multiple scopes
LeadRating::Lead
  .by_temperature("hot")
  .by_status("qualified")
  .recent
  .limit(10)

# With pagination (if using kaminari/will_paginate)
LeadRating::Lead
  .temperature_warm
  .recent
  .page(2)
  .per(25)
```

## Temperature Ratings

### Quick Rating

From the show page, click the emoji button for instant update:

```
❄️ Ice Cold (0)
🧊 Cold (1)
🌤️ Cool (2)
☀️ Warm (3)
🔥 Hot (4)
```

### Programmatic Rating

```ruby
# Method 1: Direct update
lead.update(temperature: "hot")

# Method 2: Using enum
lead.temperature_hot!

# Method 3: Via controller action
post "/leads/#{lead.id}/rate", params: { temperature: "warm" }
```

### Rating Helpers

```ruby
# Get emoji
lead.temperature_emoji  # => "🔥"

# Get CSS class for styling
lead.temperature_badge_class  # => "bg-red-200 text-red-900"

# Get ring class (for active state)
lead.temperature_ring_class   # => "ring-red-400"

# Display humanized
lead.temperature.humanize     # => "Hot"
```

### Rating Workflow

```ruby
class LeadRatingWorkflow
  def initialize(lead)
    @lead = lead
  end

  def rate_and_contact(temperature)
    @lead.update(
      temperature: temperature,
      status: "contacted",
      contacted_at: Time.current
    )
  end

  def mark_responded(temperature = nil)
    @lead.temperature = temperature if temperature.present?
    @lead.update(
      status: "responded",
      responded_at: Time.current
    )
  end

  def qualify_if_hot
    @lead.update(status: "qualified") if @lead.temperature_hot?
  end
end

# Usage
workflow = LeadRatingWorkflow.new(lead)
workflow.rate_and_contact("warm")
workflow.mark_responded("hot")
workflow.qualify_if_hot
```

## Integration Examples

### Dashboard Widget

```erb
<!-- app/views/dashboard/index.html.erb -->
<div class="dashboard-widget">
  <h3>Lead Temperature Distribution</h3>
  
  <div class="temp-chart">
    <div class="temp-stat">
      <span class="emoji">🔥</span>
      <span class="count"><%= LeadRating::Lead.temperature_hot.count %></span>
      <span class="label">Hot</span>
    </div>
    <div class="temp-stat">
      <span class="emoji">☀️</span>
      <span class="count"><%= LeadRating::Lead.temperature_warm.count %></span>
      <span class="label">Warm</span>
    </div>
    <div class="temp-stat">
      <span class="emoji">🌤️</span>
      <span class="count"><%= LeadRating::Lead.temperature_cool.count %></span>
      <span class="label">Cool</span>
    </div>
    <div class="temp-stat">
      <span class="emoji">🧊</span>
      <span class="count"><%= LeadRating::Lead.temperature_cold.count %></span>
      <span class="label">Cold</span>
    </div>
    <div class="temp-stat">
      <span class="emoji">❄️</span>
      <span class="count"><%= LeadRating::Lead.temperature_ice_cold.count %></span>
      <span class="label">Ice Cold</span>
    </div>
  </div>
</div>
```

### API Endpoint

```ruby
# config/routes.rb
namespace :api do
  namespace :v1 do
    resources :leads, only: [:index, :show] do
      member do
        patch :rate
      end
    end
  end
end

# app/controllers/api/v1/leads_controller.rb
module Api
  module V1
    class LeadsController < ApplicationController
      def index
        @leads = LeadRating::Lead.by_temperature(params[:temperature])
        render json: @leads.to_json
      end

      def show
        @lead = LeadRating::Lead.find(params[:id])
        render json: @lead.to_json
      end

      def rate
        @lead = LeadRating::Lead.find(params[:id])
        @lead.update(temperature: params[:temperature])
        render json: { temperature: @lead.temperature, emoji: @lead.temperature_emoji }
      end
    end
  end
end
```

### Scheduled Tasks

```ruby
# lib/tasks/leads.rake
namespace :leads do
  desc "Archive leads not contacted in 60 days"
  task archive_stale: :environment do
    LeadRating::Lead
      .where("contacted_at < ?", 60.days.ago)
      .where(archived: false)
      .find_each(&:archive!)
  end

  desc "Alert on hot leads"
  task alert_hot_leads: :environment do
    LeadRating::Lead.temperature_hot.each do |lead|
      NotificationService.notify_sales_team(lead)
    end
  end
end
```

Run with:
```bash
bundle exec rake leads:archive_stale
bundle exec rake leads:alert_hot_leads
```

### ActiveJob Integration

```ruby
# app/jobs/lead_qualification_job.rb
class LeadQualificationJob < ApplicationJob
  queue_as :default

  def perform(lead_id)
    lead = LeadRating::Lead.find(lead_id)
    
    # Qualification logic
    if lead.temperature_hot? && lead.status_contacted?
      lead.update(status: "qualified")
      LeadNotificationJob.perform_later(lead.id)
    end
  end
end

# Usage
LeadQualificationJob.perform_later(lead.id)
```

### Email Notifications

```ruby
# app/mailers/lead_mailer.rb
class LeadMailer < ApplicationMailer
  def hot_lead_alert(lead)
    @lead = lead
    mail(to: admin_email, subject: "🔥 Hot Lead: #{lead.company_name}")
  end

  def weekly_temperature_report
    @stats = {
      hot: LeadRating::Lead.temperature_hot.count,
      warm: LeadRating::Lead.temperature_warm.count,
      cool: LeadRating::Lead.temperature_cool.count,
      cold: LeadRating::Lead.temperature_cold.count,
    }
    mail(to: admin_email, subject: "Weekly Lead Temperature Report")
  end
end
```

## Customization

### Override Views

Copy any view to your app to customize:

```bash
# Create directory
mkdir -p app/views/lead_rating/leads

# Copy and customize
cp vendor/gems/lead-rating/app/views/lead_rating/leads/show.html.erb \
   app/views/lead_rating/leads/show.html.erb
```

### Custom Styles

Override CSS variables:

```scss
// app/assets/stylesheets/overrides.scss
:root {
  --color-hot: #ff1493;      /* Deep pink */
  --color-warm: #ff69b4;     /* Hot pink */
  --color-cool: #87ceeb;     /* Sky blue */
  --color-cold: #4169e1;     /* Royal blue */
  --color-ice-cold: #000080; /* Navy */
}
```

### Extend the Model

```ruby
# app/models/lead.rb
class Lead < LeadRating::Lead
  # Add your own associations
  has_many :interactions
  
  # Add your own scopes
  scope :vip, -> { temperature_hot.where(tier: "vip") }
  
  # Add your own methods
  def days_since_contact
    return nil unless contacted_at
    (Time.current - contacted_at).to_i.days
  end
end
```

### Extend the Controller

```ruby
# app/controllers/leads_controller.rb
class LeadsController < LeadRating::LeadsController
  before_action :check_permission

  private

  def check_permission
    redirect_to root_path unless current_user.sales?
  end
end
```

---

For more examples and integration patterns, see the main [README.md](README.md) or open an issue on GitHub!
