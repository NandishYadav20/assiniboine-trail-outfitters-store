class Admin::ProvincesController < Admin::BaseController
  before_action :set_province, only: %i[edit update]

  def index
    @provinces = Province.order(:name)
  end

  def edit; end

  def update
    if @province.update(province_params)
      redirect_to admin_provinces_path, notice: "Tax rates updated for #{@province.name}."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_province
    @province = Province.find(params[:id])
  end

  def province_params
    params.require(:province).permit(:gst, :pst, :hst)
  end
end
