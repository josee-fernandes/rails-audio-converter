class AudiosController < ApplicationController
  require 'streamio-ffmpeg'

  def create
    uploaded_file = params[:file]

    # Salva arquivo temporário
    input_path = Rails.root.join("tmp", uploaded_file.original_filename)
    File.open(input_path, "wb") { |f| f.write(uploaded_file.read) }

    # Converte para WAV
    output_path = input_path.sub_ext(".wav")
    movie = FFMPEG::Movie.new(input_path.to_s)
    movie.transcode(output_path.to_s, %w(-ar 44100 -ac 2 -f wav))

    # Cria registro e anexa WAV convertido
    audio = Audio.create!
    audio.file.attach(io: File.open(output_path), filename: "converted.wav", content_type: "audio/wav")

    render json: {
      message: "Arquivo convertido e salvo!",
      audio_id: audio.id,
      url: url_for(audio.file)
    }
  end
end