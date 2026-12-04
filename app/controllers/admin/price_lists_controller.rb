class Admin::PriceListsController < Admin::BaseController
  before_action :set_price_list

  def show
  end

  def edit
  end

  def update
    if @price_list.update(price_list_params)
      redirect_to admin_price_list_path, notice: @price_list.published? ? "料金表を公開しました。" : "料金表を下書き保存しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # 編集中のマークダウンを公開側と同じ変換で HTML にして返す（プレビュー用）
  def preview
    render html: helpers.markdown_to_html(params[:body])
  end

  private
    def set_price_list
      @price_list = PriceList.instance
    end

    def price_list_params
      params.expect(price_list: %i[body status])
    end
end
