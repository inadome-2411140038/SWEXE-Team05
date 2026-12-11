class AdminController < ApplicationController
  before_action :require_admin, except: [:login, :authenticate]

  # ログイン画面
  def login
    if Admin.exists?(id: session[:admin_id])
      redirect_to admin_index_path
    end
  end

  # ログイン認証
  def authenticate
    admin = Admin.find_by(login_id: params[:login_id].to_s)

    if admin && admin.authenticate(params[:password].to_s)
      locale = session[:locale]
      reset_session
      session[:locale] = locale if locale.present?
      session[:admin_id] = admin.id

      redirect_to admin_index_path,
                  notice: "ログインしました",
                  status: :see_other
    else
      flash.now[:alert] = "ログインIDまたはパスワードが違います"
      render :login, status: :unprocessable_entity
    end
  end

  # ログアウト
  def logout
    locale = session[:locale]
    reset_session
    session[:locale] = locale if locale.present?

    redirect_to admin_login_path,
                notice: "ログアウトしました",
                status: :see_other
  end

  def index
  end

  def spots
    @categories = Category.all
    @total_count = Spot.count
    @spots = Spot.all

    if params[:category_id].present?
      @spots = @spots.where(category_id: params[:category_id])
    end

    if params[:keyword].present?
      keyword = "%#{params[:keyword]}%"
      @spots = @spots.where("name LIKE ? OR name_kana LIKE ?", keyword, keyword)
    end

    if params[:recommended] == "true"
      @spots = @spots.where(recommended: true)
    elsif params[:recommended] == "false"
      @spots = @spots.where(recommended: false)
    end

    case params[:sort]
    when "oldest"
      @spots = @spots.order(created_at: :asc)
    when "updated"
      @spots = @spots.order(updated_at: :desc)
    when "kana"
      @spots = @spots.order(:name_kana)
    else
      @spots = @spots.order(created_at: :desc)
    end

    @result_count = @spots.count
  end

  def reviews
    @spots = Spot.order(:name_kana)
    @total_count = Review.count
    @reviews = Review.joins(:spot).includes(:spot)

    if params[:keyword].present?
      keyword = "%#{params[:keyword]}%"
      @reviews = @reviews.where(
        "spots.name LIKE ? OR spots.name_kana LIKE ?",
        keyword, keyword
      )
    end

    if params[:spot_id].present?
      @reviews = @reviews.where(spot_id: params[:spot_id])
    end

    if params[:rating].present?
      @reviews = @reviews.where(rating: params[:rating])
    end

    case params[:sort]
    when "oldest"
      @reviews = @reviews.order(created_at: :asc)
    when "rating_high"
      @reviews = @reviews.order(rating: :desc, created_at: :desc)
    when "rating_low"
      @reviews = @reviews.order(rating: :asc, created_at: :desc)
    else
      @reviews = @reviews.order(created_at: :desc)
    end

    @result_count = @reviews.count
  end

  def review_statistics
    @categories = Category.all

    # 全体の集計
    @total_reviews = Review.count
    @average_rating = Review.average(:rating)
    @total_spots = Spot.count
    @reviewed_spots = Review.distinct.count(:spot_id)

    # 観光スポットの取得
    @spots = Spot.includes(:category, :reviews)

    if params[:category_id].present?
      @spots = @spots.where(category_id: params[:category_id])
    end

    # 観光スポットごとの集計
    @statistics = @spots.map do |spot|
      reviews = spot.reviews.to_a
      count = reviews.size

      rating_counts = (1..5).map do |rating|
        reviews.count { |review| review.rating == rating }
      end

      average = count > 0 ?
        reviews.sum(&:rating).to_f / count : nil

      high_rate = count > 0 ?
        (rating_counts[3] + rating_counts[4]).to_f / count * 100 : nil

      low_rate = count > 0 ?
        (rating_counts[0] + rating_counts[1]).to_f / count * 100 : nil

      {
        spot: spot,
        count: count,
        average: average,
        rating_counts: rating_counts,
        high_rate: high_rate,
        low_rate: low_rate
      }
    end

    # 集計結果の並び替え
    case params[:sort]
    when "average"
      @statistics.sort_by! { |s| [-(s[:average] || -1), -s[:count]] }
    when "high_rate"
      @statistics.sort_by! { |s| [-(s[:high_rate] || -1), -s[:count]] }
    when "low_rate"
      @statistics.sort_by! { |s| [-(s[:low_rate] || -1), -s[:count]] }
    else
      @statistics.sort_by! { |s| -s[:count] }
    end
  end

  def delete_review
    @review = Review.find(params[:id])
  end

  def destroy_review
    @review = Review.find(params[:id])

    if @review.destroy
      redirect_to admin_reviews_path,
                  notice: "レビューを削除しました",
                  status: :see_other
    else
      redirect_to admin_reviews_path,
                  alert: "レビューを削除できませんでした",
                  status: :see_other
    end
  end

  def new
    @spot = Spot.new
    @categories = Category.all
  end

  def create
    @spot = Spot.new(spot_params.except(:sub_images))

    # 追加画像の登録
    new_images = Array(spot_params[:sub_images]).reject(&:blank?)

    if new_images.present?
      @spot.sub_images = new_images
    end

    if @spot.save
      redirect_to admin_spots_path,
                  notice: "観光スポットを登録しました"
    else
      @categories = Category.all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @spot = Spot.find(params[:id])
    @categories = Category.all
  end

  def update
    @spot = Spot.find(params[:id])

    # 通常のスポット情報を更新
    @spot.assign_attributes(spot_params.except(:sub_images))

    # 新しく選択された追加画像
    new_images = Array(spot_params[:sub_images]).reject(&:blank?)

    # 既存画像を残したまま新しい画像を追加
    if new_images.present?
      @spot.sub_images = @spot.sub_images.blobs.to_a + new_images
    end

    if @spot.save
      redirect_to admin_spots_path,
                  notice: "観光スポットを更新しました"
    else
      @categories = Category.all
      render :edit, status: :unprocessable_entity
    end
  end

  def delete
    @spot = Spot.find(params[:id])
  end

  def destroy
    @spot = Spot.find(params[:id])
    @spot.destroy

    redirect_to admin_spots_path,
                notice: "観光スポットを削除しました",
                status: :see_other
  end

  # メイン画像の削除
  def delete_image
    @spot = Spot.find(params[:id])

    if @spot.image.attached?
      @spot.image.purge
    end

    redirect_to admin_edit_path(@spot.id),
                notice: "メイン画像を削除しました",
                status: :see_other
  end

  # 追加画像の個別削除
  def delete_sub_image
    @spot = Spot.find(params[:id])
    @image = @spot.sub_images.attachments.find(params[:image_id])

    @image.purge

    redirect_to admin_edit_path(@spot.id),
                notice: "追加画像を削除しました",
                status: :see_other
  end

  private

  # 管理者ページへのアクセス制限
  def require_admin
    unless Admin.exists?(id: session[:admin_id])
      redirect_to admin_login_path,
                  alert: "ログインしてください",
                  status: :see_other
    end
  end

  def spot_params
    params.require(:spot).permit(
      :name,
      :name_kana,
      :name_en,
      :description,
      :description_en,
      :image,
      :category_id,
      :recommended,
      sub_images: []
    )
  end
end