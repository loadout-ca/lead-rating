# Lead Rating

A production-ready Rails plugin for managing sales leads with temperature-based ratings, archive functionality, and admin UI for rapid lead qualification.

![License](https://img.shields.io/badge/license-MIT-blue)
![Rails](https://img.shields.io/badge/rails-%3E%3D%208.0-red)
![Ruby](https://img.shields.io/badge/ruby-%3E%3D%203.0-cc342d)

## Features

✨ **Lead Management**
- Complete CRUD operations for leads
- Comprehensive lead data model (company info, contact details, notes)
- Search and filter capabilities
- Batch operations support

🌡️ **Temperature Rating System**
- 5-level temperature scale: ❄️ Ice Cold → 🔥 Hot
- Quick emoji-based rating buttons
- Visual temperature badges with color coding
- One-click temperature updates via AJAX

📦 **Archive Functionality**
- Soft delete via archive flag
- Quick archive/unarchive actions
- Archive status filtering
- Separate view for archived leads

🚀 **Admin UI**
- Clean, modern dashboard with statistics
- Quick-access rating buttons (emoji interface)
- Previous/Next lead navigation for rapid qualification
- Real-time lead statistics
- Responsive design (mobile-friendly)

📊 **Status Tracking**
- Lead status enum: New → Contacted → Responded → Qualified → Lost
- Status badges with visual indicators
- Automatic timestamp tracking (contacted_at, responded_at)

🎨 **Styling**
- Professional CSS with customizable colors
- Temperature-based color scheme
- Responsive grid layouts
- Print-friendly styles

📋 **Data Fields**
- Company: name, industry, website, location, country
- Contact: name, title, email, phone, LinkedIn
- Metadata: status, temperature, source, tags, notes
- Relationships: optional user association

## Installation

Add to your `Gemfile`:

```ruby
gem 'lead-rating', github: 'loadout-ca/lead-rating'
```

Run the installer:

```bash
bundle install
bin/rails lead_rating:install:migrations
bin/rails db:migrate
```

Mount the engine in `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  mount LeadRating::Engine => '/leads'
  # ... other routes
end
```

Include the CSS in your `app/assets/stylesheets/application.css`:

```css
@import 'lead_rating';
```

## Quick Start

### Basic Setup

1. **Mount the routes** (if not done above)
   ```ruby
   # config/routes.rb
   mount LeadRating::Engine => '/leads'
   ```

2. **Access the leads dashboard**
   - Navigate to `http://your-app.local/leads`

3. **Create a lead**
   - Click "New Lead" button
   - Fill in company and contact information
   - Set initial temperature rating
   - Click "Create Lead"

### Rating a Lead

Three ways to rate a lead:

**Method 1: From the Show Page**
```
Click the emoji buttons in the right sidebar:
❄️ Ice Cold (0 interest)
🧊 Cold (1 mild interest)
🌤️ Cool (2 some interest)
☀️ Warm (3 interested)
🔥 Hot (4 very interested)
```

**Method 2: From Edit Form**
```
Use the dropdown select on the edit form:
<%= f.select :temperature, ... %>
```

**Method 3: Via AJAX (JavaScript)**
```javascript
fetch(`/leads/${leadId}/rate`, {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ temperature: 'hot' })
})
```

### Navigating Leads

Use the **Previous/Next navigation** sidebar buttons:
- Fast navigation between leads for rapid qualification
- Previous/Next in ID order
- Disabled buttons when at start/end of list

```erb
<% if @next_lead %>
  <%= link_to "Next →", lead_path(@next_lead), class: "btn btn-primary" %>
<% end %>

<% if @previous_lead %>
  <%= link_to "← Previous", lead_path(@previous_lead), class: "btn btn-secondary" %>
<% end %>
```

### Filtering Leads

**Filter by Temperature**
```
All Temperatures / 🔥 Hot / ☀️ Warm / 🌤️ Cool / 🧊 Cold / ❄️ Ice Cold
```

**Filter by Status**
```
All Statuses / New / Contacted / Responded / Qualified / Lost
```

**Filter by Archive Status**
```
All Leads / Active / Archived
```

**Search**
```
Search by company name, email, or contact name
```

### Working with the Lead Model

Access the Lead model from your app:

```ruby
# Find a lead
lead = LeadRating::Lead.find(123)

# Check temperature
lead.temperature          # => "hot"
lead.temperature_emoji    # => "🔥"
lead.temperature_badge_class # => "bg-red-200 text-red-900"

# Archive/unarchive
lead.archive!
lead.unarchive!
lead.archived?            # => true/false

# Search
LeadRating::Lead.search("company name")
LeadRating::Lead.by_temperature("hot")
LeadRating::Lead.by_status("qualified")

# Scope through active/archived
LeadRating::Lead.active.count
LeadRating::Lead.archived.count

# Navigation
lead.next_lead
lead.previous_lead
```

## Routes

The plugin provides these RESTful routes:

```
GET    /leads              # Lead list with filters
GET    /leads/:id          # Show lead details
GET    /leads/new          # New lead form
POST   /leads              # Create lead
GET    /leads/:id/edit     # Edit lead form
PATCH  /leads/:id          # Update lead
DELETE /leads/:id          # Delete lead
POST   /leads/:id/rate     # Quick rate (AJAX)
POST   /leads/:id/archive  # Archive lead
POST   /leads/:id/unarchive # Unarchive lead
```

## Styling & Customization

### Temperature Colors

The CSS uses CSS variables for easy customization. Add this to your stylesheet:

```css
:root {
  --color-ice-cold: #0ea5e9;  /* Blue */
  --color-cold: #06b6d4;      /* Cyan */
  --color-cool: #eab308;      /* Yellow */
  --color-warm: #f97316;      /* Orange */
  --color-hot: #ef4444;       /* Red */
}
```

### Custom Theme

Override in `app/assets/stylesheets/overrides.css`:

```css
.temp-btn.temp-hot {
  background: #ff1493;  /* Deep pink */
  color: white;
}

.lead-rating-temp-badge.bg-red-200 {
  background: #ff1493;
  color: white;
}
```

### Form Customization

The form partial can be overridden in your app:

```erb
<!-- app/views/lead_rating/leads/_form.html.erb -->
<%= form_with model: lead, local: true do |f| %>
  <!-- custom form fields -->
<% end %>
```

## API Usage

### From Your Controller

```ruby
class DashboardController < ApplicationController
  def stats
    @hot_leads = LeadRating::Lead.temperature_hot.active
    @warm_leads = LeadRating::Lead.temperature_warm.active
    @total_leads = LeadRating::Lead.active.count
    @conversion_rate = (@hot_leads.count.to_f / @total_leads) * 100
  end
end
```

### From Views

```erb
<%= link_to lead.company_name, lead_path(lead) %>
<span class="<%= lead.temperature_badge_class %>">
  <%= lead.temperature_emoji %> <%= lead.temperature.humanize %>
</span>

<% if lead.archived? %>
  <span class="badge">Archived</span>
<% end %>
```

### Associations

Add user tracking to your User model:

```ruby
# app/models/user.rb
class User < ApplicationRecord
  has_many :leads, class_name: "LeadRating::Lead"
end
```

Then assign leads:

```ruby
lead.update(user_id: current_user.id)
```

## Migration from Existing Data

If you have existing leads in another format:

```ruby
# Create a migration to populate leads
LeadRating::Lead.create!(
  company_name: "Acme Corp",
  contact_name: "John Doe",
  contact_email: "john@acme.com",
  temperature: "warm",
  status: "contacted"
)
```

## Permissions & Access Control

Add authentication to your routes:

```ruby
# config/routes.rb
authenticate :user do
  mount LeadRating::Engine => '/leads'
end
```

Or in the controller:

```ruby
# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  before_action :authenticate_user!, if: :lead_rating_route?

  def lead_rating_route?
    request.path.start_with?('/leads')
  end
end
```

## Temperature Enum Details

| Value | Name | Emoji | Color |
|-------|------|-------|-------|
| 0 | ice_cold | ❄️ | Blue |
| 1 | cold | 🧊 | Cyan |
| 2 | cool | 🌤️ | Yellow |
| 3 | warm | ☀️ | Orange |
| 4 | hot | 🔥 | Red |

Access in code:

```ruby
lead.temperature            # => "hot"
lead.temperature_emoji      # => "🔥"
lead.temperature_hot?       # => true
lead.temperature_warm?      # => false

# Or use the enum directly
LeadRating::Lead.temperatures # => {"ice_cold"=>0, "cold"=>1, ...}
```

## Status Enum Details

| Value | Name | Badge Color |
|-------|------|------------|
| 0 | new | Blue |
| 1 | contacted | Yellow |
| 2 | responded | Purple |
| 3 | qualified | Green |
| 4 | lost | Red |

## Database Schema

```sql
CREATE TABLE lead_rating_leads (
  id bigint PRIMARY KEY,
  company_name varchar NOT NULL,
  industry varchar,
  website varchar,
  location varchar,
  country varchar,
  contact_name varchar,
  contact_first_name varchar,
  contact_last_name varchar,
  contact_title varchar,
  contact_email varchar,
  contact_linkedin varchar,
  contact_phone varchar,
  status integer DEFAULT 0,
  temperature integer DEFAULT 0,
  archived boolean DEFAULT false,
  notes text,
  tags varchar,
  source varchar,
  contacted_at datetime,
  responded_at datetime,
  user_id bigint,
  created_at datetime,
  updated_at datetime
);

CREATE INDEXES ON:
- company_name
- contact_email
- status
- temperature
- archived
- user_id
```

## Development

### Running Tests

```bash
cd test/dummy
bundle exec rails test
```

### Building Locally

```bash
# Clone the repo
git clone https://github.com/loadout-ca/lead-rating.git
cd lead-rating

# Install dependencies
bundle install

# Setup test database
cd test/dummy
bundle exec rails db:setup

# Run the test app
bundle exec rails s
```

Visit http://localhost:3000/leads

## Troubleshooting

**Leads not showing after migration?**
```bash
bin/rails db:migrate
# If it hangs, check for pending migrations:
bin/rails db:pending_migrations
```

**CSS not loading?**
Ensure you've added the import to `app/assets/stylesheets/application.css`:
```css
@import 'lead_rating';
```

**Routes not working?**
Check that the engine is mounted in `config/routes.rb`:
```ruby
mount LeadRating::Engine => '/leads'
```

**AJAX rating not working?**
Verify the CSRF token is in your layout:
```erb
<%= csrf_meta_tags %>
```

## Contributing

Bug reports and pull requests are welcome! This is a public plugin — contributions improve the entire ecosystem.

## License

MIT License - see [MIT-LICENSE](MIT-LICENSE) file for details.

## Changelog

### 1.0.0 (2025-02-21)
- Initial release
- Lead CRUD operations
- Temperature rating system with emoji UI
- Archive functionality
- Previous/Next navigation
- Comprehensive filtering
- Professional CSS styling
- Full documentation

## Support

Questions? Issues? Ideas?
- Open an issue on [GitHub](https://github.com/loadout-ca/lead-rating/issues)
- Check the [Wiki](https://github.com/loadout-ca/lead-rating/wiki) for more examples

---

**Made with ❤️ by Loadout**
