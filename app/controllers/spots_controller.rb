
class SpotsController < ApplicationController
  def index
    @categories = Category.all
    @spots = Spot.all

    if params[:category_id].present?
      @spots = @spots.where(category_id: params[:category_id])
    end

    if params[:keyword].present?
      @spots = @spots.where("name LIKE ?", "%#{params[:keyword]}%")
    end
  end

  def show
    @spot = Spot.find(params[:id])
    @reviews = @spot.reviews.order(created_at: :desc)

    # 詳細ページへ移動する直前のページを取得
    previous_url = request.referer
    @back_path = url_from(previous_url) || spots_path

    # 戻り先のページ名を判定
    if previous_url.present? && previous_url.include?(recommendations_path)
      @back_label = t("site.categories")
    elsif previous_url.present? && previous_url.include?(root_path)
      @back_label = t("site.home")
    else
      @back_label = t("site.spots")
    end
  end
end
