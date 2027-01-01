class LeadsController < ApplicationController
  def index
    if admin?
      @leads = Lead.order(created_at: :desc)
    else
      @leads = current_user.leads.order(created_at: :desc)
    end

    # Search
    if params[:search].present?
      search = "%#{params[:search]}%"

      @leads = @leads.where(
        "name LIKE :search OR mobile LIKE :search OR email LIKE :search",
        search: search
      )
    end

    # Status filter
    if params[:status].present?
      @leads = @leads.where(status: params[:status])
    end
  end

  def show
    @lead = Lead.find(params[:id])
    @follow_ups = @lead.follow_ups.order(created_at: :desc)
  end

  def new
    @lead = Lead.new
  end

  def create
    @lead = Lead.new(lead_params)

    # Agar admin ne user select nahi kiya,
    # to current user ko assign kar do
    @lead.assigned_to_id ||= current_user.id

    if @lead.save
      redirect_to leads_path, notice: "Lead successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @lead = Lead.find(params[:id])
  end

  def update_status
    @lead = Lead.find(params[:id])

    unless admin? || @lead.assigned_to_id == current_user.id
      respond_to do |format|
        format.json do
          render json: { error: "Unauthorized" }, status: :unauthorized
        end

        format.html do
          redirect_to pipeline_path, alert: "Unauthorized"
        end
      end

      return
    end

    unless Lead::STATUSES.include?(params[:status])
      respond_to do |format|
        format.json do
          render json: {
            success: false,
            error: "Invalid status"
          }, status: :unprocessable_entity
        end

        format.html do
          redirect_to pipeline_path, alert: "Invalid status"
        end
      end

      return
    end

    @lead.update!(status: params[:status])

    respond_to do |format|
      format.json do
        render json: {
          success: true,
          lead_id: @lead.id,
          status: @lead.status
        }
      end

      format.html do
        redirect_to pipeline_path,
                    notice: "Lead status updated successfully."
      end
    end
  end

  def destroy
    @lead = Lead.find(params[:id])
    @lead.destroy

    redirect_to leads_path, notice: "Lead deleted."
  end
  def pipeline
    if admin?
      @leads = Lead.includes(:assigned_to).order(created_at: :desc)
    else
      @leads = current_user.leads
                          .includes(:assigned_to)
                          .order(created_at: :desc)
    end
  end

  private

  def lead_params
  params.require(:lead).permit(
    :name,
    :mobile,
    :email,
    :product,
    :source,
    :status,
    :assigned_to_id
  )
end
end
