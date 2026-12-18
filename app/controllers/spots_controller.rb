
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

    # 詳細ページの戻り先を判定
    case params[:from]
    when "home"
      @back_path = root_path
      @back_label = t("site.home")
    when "spots"
      @back_path = spots_path
      @back_label = t("site.spots")
    when "recommendations"
      @back_path = recommendations_path
      @back_label = t("site.categories")
    else
      # fromが指定されていない場合は従来のrefererを利用
      previous_url = request.referer
      @back_path = url_from(previous_url) || spots_path

      previous_path = URI.parse(previous_url).path if previous_url.present?

      if previous_path == recommendations_path
        @back_label = t("site.categories")
      elsif previous_path == root_path
        @back_label = t("site.home")
      else
        @back_label = t("site.spots")
      end
    end
  end
end
