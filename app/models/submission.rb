class Submission < ApplicationRecord
  validates :email_content, presence: true, length: { maximum: 7000 }
  
  before_create :generate_reference_id
  
  private
  
  def generate_reference_id
    self.reference_id = "MM#{Time.current.strftime('%Y%m%d%H%M%S')}#{SecureRandom.hex(4).upcase}"
  end
end
