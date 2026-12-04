class NewsController < ApplicationController
  def index
    @news_list = News.visible
  end

  def show
    @news = News.visible.find(params[:id])
  end
end
