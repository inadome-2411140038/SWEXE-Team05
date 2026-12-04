class ReviewsController < ApplicationController
  def new
    @spot = Spot.find(params[:spot_id])
    @review = @spot.reviews.build
  end

  def confirm
    @spot = Spot.find(params[:spot_id])
    @review = @spot.reviews.build(review_params)

    if @review.valid?
      render :confirm
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @spot = Spot.find(params[:spot_id])
    @review = @spot.reviews.build(review_params)

    render :new
  end

  def create
    @spot = Spot.find(params[:spot_id])
    @review = @spot.reviews.build(review_params)

    if @review.save
      redirect_to completed_spot_reviews_path(@spot), status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def completed
    @spot = Spot.find(params[:spot_id])
  end

  private

  def review_params
    params.require(:review).permit(:rating, :comment)
  end
end