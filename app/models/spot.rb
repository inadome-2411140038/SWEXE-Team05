class Spot < ApplicationRecord
  has_one_attached :image
  has_many_attached :sub_images

  belongs_to :category
  has_many :reviews, dependent: :destroy

  validates :name, presence: true

  validates :name_kana,
            format: {
              with: /\A[ぁ-ゖー　 ]+\z/,
              message: "はひらがなで入力してください"
            },
            allow_blank: true
end