class SongsController < ApplicationController
  def index
    @songs = Song.visible.with_attached_jacket
  end

  def show
    @song = Song.visible.find(params[:id])
  end
end
