module LeadRating
  class LeadsController < ApplicationController
    before_action :set_lead, only: [:show, :edit, :update, :destroy, :rate]
    
    def index
      @leads = Lead.all
      
      # Filters
      @leads = @leads.by_temperature(params[:temperature]) if params[:temperature].present?
      @leads = @leads.by_status(params[:status]) if params[:status].present?
      @leads = @leads.search(params[:search]) if params[:search].present?
      
      # Archive filter
      if params[:archived] == "true"
        @leads = @leads.archived
      elsif params[:archived] == "false"
        @leads = @leads.active
      end
      
      @leads = @leads.recent.page(params[:page]).per(50)
      
      # Stats
      @stats = {
        total: Lead.count,
        active: Lead.active.count,
        archived: Lead.archived.count,
        hot: Lead.temperature_hot.count,
        warm: Lead.temperature_warm.count,
        cool: Lead.temperature_cool.count,
        cold: Lead.temperature_cold.count,
        ice_cold: Lead.temperature_ice_cold.count
      }
    end

    def show
      @next_lead = @lead.next_lead
      @previous_lead = @lead.previous_lead
    end

    def new
      @lead = Lead.new
    end

    def create
      @lead = Lead.new(lead_params)
      
      if @lead.save
        redirect_to @lead, notice: "Lead created successfully."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @lead.update(lead_params)
        redirect_to @lead, notice: "Lead updated successfully."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @lead.destroy
      redirect_to leads_url, notice: "Lead deleted successfully."
    end

    # Quick rate endpoint (AJAX)
    def rate
      if @lead.update(temperature: params[:temperature])
        render json: { 
          success: true, 
          temperature: @lead.temperature,
          emoji: @lead.temperature_emoji
        }
      else
        render json: { success: false, errors: @lead.errors }, status: :unprocessable_entity
      end
    end

    # Archive endpoint
    def archive
      @lead = Lead.find(params[:id])
      @lead.archive!
      redirect_to leads_url, notice: "Lead archived."
    end

    # Unarchive endpoint
    def unarchive
      @lead = Lead.find(params[:id])
      @lead.unarchive!
      redirect_to leads_url, notice: "Lead unarchived."
    end

    private

    def set_lead
      @lead = Lead.find(params[:id])
    end

    def lead_params
      params.require(:lead).permit(
        :company_name, :industry, :website, :location, :country,
        :contact_name, :contact_first_name, :contact_last_name,
        :contact_title, :contact_email, :contact_linkedin, :contact_phone,
        :status, :temperature, :notes, :tags, :source, :archived, :user_id,
        :contacted_at, :responded_at
      )
    end
  end
end
