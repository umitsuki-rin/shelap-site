class HomeController < ApplicationController
  def index
    @site_setting = SiteSetting.instance
    @profile = Profile.instance
    @songs = Song.visible.with_attached_jacket.limit(3)
    @news_list = News.visible.limit(3)
    @price_list = PriceList.instance
    @contact = Contact.new
  end
end
