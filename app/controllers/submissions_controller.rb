class SubmissionsController < ApplicationController
  def new
    @submission = Submission.new
  end
  
  def create
    @submission = Submission.new(submission_params)
    @submission.email_address = "gmail-submissions@minutemoney.com" # Set default email
    
    # Skip database operations - just send directly to Google Sheets
    if send_to_google_sheets(params[:submission])
      redirect_to submissions_path, notice: 'Submission sent successfully!'
    else
      flash.now[:alert] = 'Failed to send to Google Sheets. Please try again.'
      render :new, status: :unprocessable_entity
    end
  end
  
  def index
    @submissions = Submission.order(created_at: :desc).limit(10)
  end
  
  private
  
  def submission_params
    params.require(:submission).permit(:email_content, :email_address)
  end
  
  def send_to_google_sheets(submission_data)
    begin
      # Define credentials directly as a hash
      credentials = {
        "type": "service_account",
        "project_id": "minute-money-dbs",
        "private_key_id": "6a772642df260fe656b96e84aa3a5e6b4f2b791c",
        "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQC9/HLF5bt8ZALF\nKouzdagLphseUenOya0guEIUCtouyPmj0mmoaYsIFT7dSOGdiwyur4Pnf+kSHY+z\nSbAplr3VOjlN0WXDqSF+GJWxCxoa6NqbjR4ykHJ1dRNwHLcHDfXCAq7dPP8ZT8RJ\nAgBlyzjXML4lMUUY/o8Wa70tCt4cJ2CxtnkOcBCcZ4HFgp1rPA0qjZVvk4djqX3e\njrIeNz84c/fYQo6XezL7NBiMnhoPbpxXrgGM9w1UgdI7IjQwudM1fGerKTiyNFRw\nZcwoWWFXUvsuRxcRGGO4bfmbKX3E8An4/dWIgTHb3kAmdb9bs3Pf/al3sJJh5MI4\nvqd14SfLAgMBAAECggEAUMi2mPWdqj/weZwkuRNveDySTWsxSw+wgTg4SMNwkPI+\nTG2dJdJzHuXBzGBAJzhIFUNmiBp4pY5SWz8bHCQP5koSscc3SWJybmbPx+9bk1Ou\nGPSBgaiwMsesk0ByhxplhLCVYFeedUnYwd6LAr3OFpqQT8pKgl1DxJndX/i+ByPv\noAF9eFhJ7ZOwICLYXAllb6C8yjA+8KO9UNodG7om/zs1TeF0MwXJEy+E6tjt7z7k\nvXswnWeI7B7PvhS5HXYWRy34q3U18DfWkPzt7wGPrfQHU5rLMFnXS8wVD6SdYnHi\n+vac54jom4mVkA7R0UBhNhTo6Dlg7Hy74Ht3B+gYOQKBgQDl5dMoRx/iJJoVybQ3\nZI3ibU57YlsHmZ7uTkzjU1/TTCT5/XxhzS02Fhu5Goa3vJsOdiZ4XNOSHt8iZM0y\nQXAJVoj5VsQXu2QUQjSAb0lJJgXr/gCJytT4iBk0kQhokY+ZKLDGRiR+R6tG9Pts\nq88f2dDb1SwGkqdVcfEVVwX03QKBgQDTjo7QVaRKYLYLf98dCAO+dTRU09du+p9T\nyBRVwwMfzzjkp7x2z4XQM+/6l82lZtYNlpF75h8kay+ePKWeAvRksDw8Pa/nNsDm\n7RL7KG90BBsskgJ0S4k/nIRZC7GkJrJmDsOC7ycPa95fw4Vr4o25D+cDecOLta+u\n48iDdJoQxwKBgACnCFRi70o7BFzvd514oZZ07PYYr110KClQ+5Lhl7IH00sKVyIH\n7QrsQSPjWWKIHICMAUvyJ3+Qqt10H8j2upSsNDNQ9bmDhKMyFOgQaMrWWsnyrJm3\ng6c466lkh/uT/i5XGTlW1Z+uIGRRKa2DR1E10wvsrPVP0T3C1wZSeufZAoGAOYYd\n1xAyZ/b8CQxwAljXi8YawKYJgiergwB4ZwlrpA6YjbP+TuAGpqI4so7sX/kiYvd5\n/5KHDUQH4qLi9aAgC/DPsCGl3tzIfwIfkyNfitBDA0+AU1bmruFEK2I+nz/WamHB\nT6zvlgXipW9oq/kiSBvG2O8W+LoiVw+gyf2+lqkCgYB0fPOuMVdPBdN3Og/X7A6+\nxOG56yn05firsCTOJ66enXJN/kyem0xb97estvbf+yrGOxpm6+guJOwDB5/SYASe\nMEEXUD44H3+tQAeu9/0cB2oV6tTE15/2m+2tLj4MZGNe+2oPQM7rbh0kBKbaiOKL\nfW9RIucm0CxKNL9RaE/7OA==\n-----END PRIVATE KEY-----\n",
        "client_email": "database-mm@minute-money-dbs.iam.gserviceaccount.com",
        "client_id": "104962553544272421424",
        "auth_uri": "https://accounts.google.com/o/oauth2/auth",
        "token_uri": "https://oauth2.googleapis.com/token",
        "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
        "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/database-mm%40minute-money-dbs.iam.gserviceaccount.com",
        "universe_domain": "googleapis.com"
      }      
      
      # Create Google Drive session using Google Auth directly
      require 'google_drive'
      require 'googleauth'
      
      # Create credentials using Google Auth
      auth_creds = Google::Auth::ServiceAccountCredentials.make_creds(
        json_key_io: StringIO.new(credentials.to_json),
        scope: ['https://www.googleapis.com/auth/drive', 'https://www.googleapis.com/auth/spreadsheets']
      )
      
      # Create Google Drive session with the authenticated credentials
      session = GoogleDrive::Session.new(auth_creds)
      
      # Open the spreadsheet by URL (using your working spreadsheet)
      spreadsheet = session.spreadsheet_by_url("https://docs.google.com/spreadsheets/d/1JB4UFZqh0knGqZ0wNaXR9Ujf-_kv5NC9fyvfzNbCNF4/edit")
      
      # Open the first worksheet
      worksheet = spreadsheet.worksheets.first
      
      # Add headers if this is the first submission (row 1 is empty)
      if worksheet.num_rows == 0
        worksheet[1, 1] = "Reference ID"
        worksheet[1, 2] = "Email Content"
        worksheet[1, 3] = "Submitted At"
        worksheet[1, 4] = "IP Address"
        worksheet[1, 5] = "User Agent"
        worksheet.save
      end
      
      # Find the next empty row (after headers)
      next_row = worksheet.num_rows + 1
      
      # Generate a unique reference ID
      reference_id = "MM#{Time.current.strftime('%Y%m%d%H%M%S')}#{SecureRandom.hex(4).upcase}"
      
      # Write the submission data to the next row
      worksheet[next_row, 1] = reference_id
      worksheet[next_row, 2] = submission_data[:email_content]
      worksheet[next_row, 3] = Time.current.strftime('%Y-%m-%d %H:%M:%S')
      worksheet[next_row, 4] = request.remote_ip
      worksheet[next_row, 5] = request.user_agent
      
      # Save changes to the worksheet
      worksheet.save
      
      Rails.logger.info "Successfully sent to Google Sheets: #{reference_id} at row #{next_row}"
      true
      
    rescue LoadError => e
      Rails.logger.error "Google Drive gem not available: #{e.message}"
      Rails.logger.error "Please add 'gem \"google_drive\"' to your Gemfile"
      false
    rescue => e
      Rails.logger.error "Failed to send to Google Sheets: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      false
    end
  end
end
