class ReviewsController < ApplicationController
  before_action :set_facility, only: %i[new create]
  before_action :set_review, only: %i[edit update destroy]

  def new
    @review = current_user.reviews.new
  end

  def create
    @review = current_user.reviews.new(review_params)
    @review.facility = @facility

    if @review.save
      redirect_to facility_path(@facility), success: "口コミを投稿しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @facility = @review.facility  # shallow: trueを使用しているため、editにfacility_idのURLが含まれていない。
  end                             # →そのため、set_facilityは使用できない。

  def update
    if @review.update(review_params)
      redirect_to @review.facility, success: "口コミの編集を行いました"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @review.destroy!
    # respond_to:「届いたリクエストがどんな形式を求めているか」を判定して、形式ごとに処理を分岐させる仕組み
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @review.facility, success: "口コミを削除しました", status: :see_other }
    end
  end



  private

  def review_params
    params.require(:review).permit(:cost_rating, :medical_rating, :facility_rating, :comment)
  end

  def set_facility
    @facility = Facility.find(params[:facility_id])
  end

  def set_review
    @review = current_user.reviews.find(params[:id])
  end
end
