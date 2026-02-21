# GitHub Setup Instructions

## Repository Created Locally

The lead-rating plugin has been created and initialized as a git repository at:
```
~/.openclaw/workspace/lead-rating-plugin
```

Current status:
```bash
✓ Git repository initialized
✓ All files committed (20 files)
✓ Ready to push to GitHub
```

## Push to GitHub

### Option 1: Using GitHub CLI (Recommended)

If you have `gh` CLI installed:

```bash
cd ~/.openclaw/workspace/lead-rating-plugin

# Create repository on GitHub and push
gh repo create loadout-ca/lead-rating --public --source=. --remote=origin --push
```

### Option 2: Manual Setup

#### Step 1: Create Repository on GitHub

1. Go to https://github.com/loadout-ca
2. Click "New" to create a new repository
3. Name it: `lead-rating`
4. Description: `Temperature-based lead rating system for Rails`
5. Choose: **Public**
6. Do NOT initialize with README (we already have one)
7. Click "Create repository"

#### Step 2: Add Remote & Push

```bash
cd ~/.openclaw/workspace/lead-rating-plugin

# Remove existing remote (if any)
git remote remove origin 2>/dev/null || true

# Add GitHub remote
git remote add origin https://github.com/loadout-ca/lead-rating.git

# Ensure main branch
git branch -M main

# Push to GitHub
git push -u origin main
```

#### Step 3: Verify

Visit https://github.com/loadout-ca/lead-rating in your browser.

You should see:
- ✓ README.md with full documentation
- ✓ USAGE.md with examples
- ✓ MIT-LICENSE
- ✓ Code files organized in proper Rails plugin structure
- ✓ 20 files committed

### Option 3: SSH Push (if SSH keys are configured)

```bash
cd ~/.openclaw/workspace/lead-rating-plugin

git remote add origin git@github.com:loadout-ca/lead-rating.git
git branch -M main
git push -u origin main
```

## After Pushing to GitHub

### 1. Update Repository Settings

On GitHub repository page (loadout-ca/lead-rating):

**Settings Tab:**
- [ ] Add repository description: "Temperature-based lead rating system for Rails"
- [ ] Add topics: `rails`, `plugin`, `gem`, `sales-leads`, `crm`
- [ ] Set homepage: (optional) https://github.com/loadout-ca/lead-rating

**About Section:**
- [ ] Add description
- [ ] Add link to README

### 2. Create Release Tag

```bash
cd ~/.openclaw/workspace/lead-rating-plugin

# Create version tag
git tag -a v1.0.0 -m "Initial release of lead-rating plugin"

# Push tags
git push origin --tags
```

Then on GitHub:
- Go to Releases
- Click "Draft a new release"
- Select tag `v1.0.0`
- Add release notes:

```markdown
# Lead Rating v1.0.0

Initial release of the lead-rating Rails plugin.

## Features

✨ **Temperature Rating System**
- 5-level scale with emoji UI (❄️ → 🔥)
- AJAX quick-rating buttons
- Color-coded temperature badges

📦 **Archive Functionality**  
- Soft delete with archive flag
- Archive/unarchive actions
- Separate views for archived leads

🚀 **Admin UI**
- Dashboard with statistics
- Previous/Next navigation for rapid qualification
- Responsive design

🎨 **Professional Styling**
- Complete CSS with customizable colors
- Temperature-based color scheme
- Print-friendly styles

## Installation

```ruby
gem 'lead-rating', github: 'loadout-ca/lead-rating'
```

See README.md for full documentation.

## License

MIT License - see MIT-LICENSE for details.
```

### 3. Add to Gemfile in Projects

Once pushed, other projects can add:

```ruby
# Gemfile
gem 'lead-rating', github: 'loadout-ca/lead-rating'

# Or later, from RubyGems (if published):
# gem 'lead-rating', '~> 1.0.0'
```

## File Structure

The plugin is organized as a Rails Engine:

```
lead-rating-plugin/
├── app/
│   ├── assets/stylesheets/
│   │   └── lead_rating.css        # Complete styling
│   ├── controllers/
│   │   └── lead_rating/
│   │       └── leads_controller.rb # REST endpoints
│   ├── models/
│   │   └── lead_rating/
│   │       └── lead.rb            # Lead model with enums
│   └── views/
│       └── lead_rating/leads/
│           ├── index.html.erb     # List with filters
│           ├── show.html.erb      # Detail with rating UI
│           ├── new.html.erb       # Create form
│           ├── edit.html.erb      # Edit form
│           └── _form.html.erb     # Shared form partial
├── config/
│   └── routes.rb                  # Engine routes
├── db/
│   └── migrate/
│       └── 001_create_lead_rating_leads.rb
├── lib/
│   ├── lead_rating.rb            # Main module
│   ├── lead_rating/
│   │   ├── engine.rb             # Rails Engine setup
│   │   └── version.rb            # Version constant
├── README.md                       # Main documentation
├── USAGE.md                        # Usage guide & examples
├── lead-rating.gemspec            # Gem specification
├── Gemfile                        # Development dependencies
├── Rakefile                       # Rake tasks
├── MIT-LICENSE                    # License
└── .gitignore                     # Git configuration
```

## Gem Publishing (Optional)

To make it available via `gem 'lead-rating'` from RubyGems:

### 1. Create RubyGems Account

Visit: https://rubygems.org/sign_up

### 2. Build the Gem

```bash
cd ~/.openclaw/workspace/lead-rating-plugin

# Build gem
gem build lead-rating.gemspec

# Output: lead-rating-1.0.0.gem
```

### 3. Publish to RubyGems

```bash
gem push lead-rating-1.0.0.gem
```

After publishing:
- Users can install with: `gem 'lead-rating', '~> 1.0.0'`
- Available at: https://rubygems.org/gems/lead-rating

## Documentation Hosting (Optional)

Host documentation on a static site:

### Option 1: GitHub Pages

```bash
cd ~/.openclaw/workspace/lead-rating-plugin

# Create docs directory
mkdir -p docs

# Copy README & USAGE to docs/
cp README.md docs/index.md
cp USAGE.md docs/guide.md

# Commit and push
git add docs/
git commit -m "Add documentation for GitHub Pages"
git push origin main
```

Then enable GitHub Pages:
1. Go to Settings → Pages
2. Set source to "main branch /docs folder"
3. Docs available at: https://loadout-ca.github.io/lead-rating/

### Option 2: RubyDocs

Automatic documentation generation when published to RubyGems:
- Available at: https://rubydoc.info/gems/lead-rating

## Verification Checklist

- [ ] Repository created on GitHub
- [ ] Code pushed to `loadout-ca/lead-rating`
- [ ] README.md visible on GitHub
- [ ] All files properly committed (20 files)
- [ ] .gitignore working correctly
- [ ] Can clone locally: `git clone https://github.com/loadout-ca/lead-rating.git`
- [ ] Can install from GitHub:
  ```ruby
  gem 'lead-rating', github: 'loadout-ca/lead-rating'
  bundle install
  ```
- [ ] Can run migrations: `bin/rails lead_rating:install:migrations`
- [ ] Can access at: http://localhost:3000/leads

## Troubleshooting

### Remote Already Exists

```bash
git remote remove origin
git remote add origin https://github.com/loadout-ca/lead-rating.git
```

### Permission Denied (SSH)

Use HTTPS instead of SSH:
```bash
git remote set-url origin https://github.com/loadout-ca/lead-rating.git
```

### Push Fails with "No such device or address"

Network issue. Try:
```bash
# Check connectivity
ping github.com

# Try again
git push -u origin main
```

## Next Steps

1. **Create GitHub Issues Template** (optional)
   - New Issue → Set up templates
   - Add: Bug report, Feature request, Documentation

2. **Add GitHub Actions** (optional)
   ```yaml
   name: Tests
   on: [push, pull_request]
   jobs:
     test:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v2
         - name: Setup Ruby
           uses: ruby/setup-ruby@v1
   ```

3. **Create CONTRIBUTING.md** (optional)
   - Guidelines for contributors
   - Development setup
   - Pull request process

4. **Announce** 
   - Share on Twitter/LinkedIn
   - Post to Rails forums
   - Add to awesome-rails lists

---

Questions? Issues? Open an issue on GitHub: https://github.com/loadout-ca/lead-rating/issues
