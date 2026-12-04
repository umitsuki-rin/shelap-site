class Admin::SiteSettingsController < Admin::BaseController
  before_action :set_site_setting

  def show
  end

  def edit
  end

  def update
    if @site_setting.update(site_setting_params)
      redirect_to admin_site_setting_path, notice: "サイト設定を更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
    def set_site_setting
      @site_setting = SiteSetting.instance
    end

    def site_setting_params
      params.fetch(:site_setting, {}).permit(:top_image)
    end
end
