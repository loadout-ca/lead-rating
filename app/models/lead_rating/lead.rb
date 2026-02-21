module LeadRating
  class Lead < ApplicationRecord
    self.table_name = 'lead_rating_leads'

    # Associations
    belongs_to :user, optional: true, class_name: "User"

    # Validations
    validates :company_name, presence: true
    validates :contact_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

    # Enums
    enum :temperature, {
      ice_cold: 0,
      cold: 1,
      cool: 2,
      warm: 3,
      hot: 4
    }, prefix: true

    enum :status, {
      new: 0,
      contacted: 1,
      responded: 2,
      qualified: 3,
      lost: 4
    }, prefix: true

    # Scopes
    scope :active, -> { where(archived: false) }
    scope :archived, -> { where(archived: true) }
    scope :recent, -> { order(created_at: :desc) }
    scope :by_temperature, ->(temp) { where(temperature: temp) if temp.present? }
    scope :by_status, ->(status) { where(status: status) if status.present? }
    scope :search, ->(query) {
      return all if query.blank?
      where(
        "company_name ILIKE ? OR contact_email ILIKE ? OR contact_name ILIKE ?",
        "%#{query}%", "%#{query}%", "%#{query}%"
      )
    }

    # Archive/Unarchive
    def archive!
      update(archived: true)
    end

    def unarchive!
      update(archived: false)
    end

    def archived?
      archived == true
    end

    # Temperature helpers
    def temperature_emoji
      case temperature
      when "ice_cold" then "❄️"
      when "cold" then "🧊"
      when "cool" then "🌤️"
      when "warm" then "☀️"
      when "hot" then "🔥"
      else "❓"
      end
    end

    def temperature_badge_class
      case temperature
      when "ice_cold" then "bg-blue-200 text-blue-900"
      when "cold" then "bg-cyan-200 text-cyan-900"
      when "cool" then "bg-yellow-200 text-yellow-900"
      when "warm" then "bg-orange-200 text-orange-900"
      when "hot" then "bg-red-200 text-red-900"
      else "bg-gray-200 text-gray-900"
      end
    end

    def temperature_ring_class
      case temperature
      when "ice_cold" then "ring-blue-400"
      when "cold" then "ring-cyan-400"
      when "cool" then "ring-yellow-400"
      when "warm" then "ring-orange-400"
      when "hot" then "ring-red-400"
      else "ring-gray-400"
      end
    end

    # Status helpers
    def status_badge_class
      case status
      when "new" then "bg-blue-100 text-blue-800"
      when "contacted" then "bg-yellow-100 text-yellow-800"
      when "responded" then "bg-purple-100 text-purple-800"
      when "qualified" then "bg-green-100 text-green-800"
      when "lost" then "bg-red-100 text-red-800"
      else "bg-gray-100 text-gray-800"
      end
    end

    # Navigation
    def next_lead
      Lead.where("id > ?", id).first
    end

    def previous_lead
      Lead.where("id < ?", id).last
    end
  end
end
