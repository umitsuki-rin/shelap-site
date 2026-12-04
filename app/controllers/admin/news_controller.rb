class Admin::NewsController < Admin::BaseController
  before_action :set_news, only: %i[edit update destroy]

  def index
    @news_list = News.order(published_on: :desc, id: :desc)
  end

  def new
    @news = News.new
  end

  def create
    @news = News.new(news_params)

    if @news.save
      redirect_to admin_news_index_path, notice: "お知らせ「#{@news.title}」を#{status_label(@news)}しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @news.update(news_params)
      redirect_to admin_news_index_path, notice: "お知らせ「#{@news.title}」を#{status_label(@news)}しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @news.destroy!
    redirect_to admin_news_index_path, notice: "お知らせを削除しました。", status: :see_other
  end

  private
    def set_news
      @news = News.find(params[:id])
    end

    def news_params
      params.expect(news: %i[title body image published_on status])
    end

    def status_label(record)
      record.published? ? "公開" : "下書き保存"
    end
end
