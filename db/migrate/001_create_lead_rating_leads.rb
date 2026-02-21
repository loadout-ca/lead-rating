class CreateLeadRatingLeads < ActiveRecord::Migration[8.0]
  def change
    create_table :lead_rating_leads do |t|
      # Company Information
      t.string :company_name, null: false
      t.string :industry
      t.string :website
      t.string :location
      t.string :country

      # Contact Information
      t.string :contact_name
      t.string :contact_first_name
      t.string :contact_last_name
      t.string :contact_title
      t.string :contact_email
      t.string :contact_linkedin
      t.string :contact_phone

      # Lead Status & Temperature
      t.integer :status, default: 0, comment: "0=new, 1=contacted, 2=responded, 3=qualified, 4=lost"
      t.integer :temperature, default: 0, comment: "0=ice_cold, 1=cold, 2=cool, 3=warm, 4=hot"
      t.boolean :archived, default: false

      # Metadata
      t.text :notes
      t.string :tags
      t.string :source

      # Tracking
      t.datetime :contacted_at
      t.datetime :responded_at

      # Association
      t.references :user, foreign_key: true, optional: true

      t.timestamps
    end

    add_index :lead_rating_leads, :company_name
    add_index :lead_rating_leads, :contact_email
    add_index :lead_rating_leads, :status
    add_index :lead_rating_leads, :temperature
    add_index :lead_rating_leads, :archived
    add_index :lead_rating_leads, :user_id
  end
end
