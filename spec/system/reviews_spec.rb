require 'rails_helper'

RSpec.describe "口コミ", type: :system do
  describe '口コミ一覧表示' do
    let(:facility) { create(:facility) }
    context '口コミが存在する場合' do
      before do
        create(:review, facility: facility, cost_rating: 3, medical_rating: 2, facility_rating: 5, comment: '最新の設備がそろってました')
        create(:review, facility: facility, cost_rating: 5, medical_rating: 4, facility_rating: 5, comment: '全体的に素敵な施設でした')
      end

      it '個別の口コミ内容が表示される' do
        visit facility_path(facility)

        expect(page).to have_content('最新の設備がそろってました')
        expect(page).to have_content('全体的に素敵な施設でした')
      end

      it '平均評価が表示される' do
        visit facility_path(facility)

        expect(page).to have_content('評価サマリー')
        expect(page).to have_content('費用')
        expect(page).to have_content('4.0 / 5')
        expect(page).to have_content('医療')
        expect(page).to have_content('3.0 / 5')
        expect(page).to have_content('環境')
        expect(page).to have_content('5.0 / 5')
      end
    end

    context '口コミが0件の場合' do
      it '「口コミがありません」と表示される' do
        visit facility_path(facility)

        expect(page).to have_content('口コミがありません')
      end
    end
  end

  describe "口コミの編集・削除", type: :system do
    let!(:user) { create(:user) }
    let!(:other_user) { create(:user) }
    let!(:facility) { create(:facility) }

    context "ログイン済みの場合" do
      before { login_as(user) }
      context "自身が投稿した口コミの場合" do
        let!(:review) { create(:review, user: user, facility: facility) }

        it "口コミを編集することができる" do
          visit edit_review_path(review)
          fill_in 'review[comment]', with: 'コメントの更新'
          click_button '投稿'

          expect(page).to have_content('コメントの更新')
        end

        it "口コミを削除することができる" do
          visit facility_path(facility)

          expect {
            click_link '削除'
            accept_confirm
            expect(page).to have_no_css("#review_#{review.id}")
          }.to change(Review, :count).by(-1)
        end
      end

      context "他人の投稿した口コミの場合" do
        let!(:other_review) { create(:review, user: other_user, facility: facility) }
        it "編集・削除ボタンが表示されない" do
          visit facility_path(facility)

          expect(page).not_to have_link('削除')
          expect(page).not_to have_link('編集')
        end
      end
    end

    context "未ログインの場合" do
      let!(:review) { create(:review, user: user, facility: facility) }

      it "編集・削除ボタンが表示されない" do
        visit facility_path(facility)

        expect(page).not_to have_link('削除')
        expect(page).not_to have_link('編集')
      end
    end
  end
end
