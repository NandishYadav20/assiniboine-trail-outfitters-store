class Admin::PagesController < Admin::BaseController
  before_action :set_page, only: %i[edit update]

  def index
    @pages = Page.order(:slug)
  end

  def edit; end

  def update
    if @page.update(page_params)
      redirect_to admin_pages_path, notice: "Page saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_page
    @page = Page.find(params[:id])
  end

  def page_params
    params.require(:page).permit(:title, :body)
  end
end
