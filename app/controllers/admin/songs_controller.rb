class Admin::SongsController < Admin::BaseController
  before_action :set_song, only: %i[edit update destroy]

  def index
    @songs = Song.order(released_on: :desc, id: :desc)
  end

  def new
    @song = Song.new
  end

  def create
    @song = Song.new(song_params)

    if @song.save
      redirect_to admin_songs_path, notice: "楽曲「#{@song.title}」を#{status_label(@song)}しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @song.update(song_params)
      redirect_to admin_songs_path, notice: "楽曲「#{@song.title}」を#{status_label(@song)}しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @song.destroy!
    redirect_to admin_songs_path, notice: "楽曲を削除しました。", status: :see_other
  end

  private
    def set_song
      @song = Song.find(params[:id])
    end

    def song_params
      params.expect(song: [ :title, :released_on, :jacket, :description, :status, *Song::STREAMING_SERVICES.map { |s| :"#{s[:key]}_url" } ])
    end

    def status_label(record)
      record.published? ? "公開" : "下書き保存"
    end
end
