import sys
from pyngrok import ngrok

try:
    print("Initializing Ngrok Public Tunnel for RuralCare AI on port 8000...")
    public_url = ngrok.connect(8000).public_url
    print("\n" + "="*60)
    print("🚀 RURALCARE AI IS NOW LIVE AND PUBLICLY ACCESSIBLE WORLDWIDE!")
    print(f"👉 Public Live URL: {public_url}")
    print("="*60 + "\n")
    print("Share this link with anyone on any laptop, phone, or tablet!")
    print("Press Ctrl+C in terminal to stop public sharing.")
    
    # Keep running
    import time
    while True:
        time.sleep(1)
except Exception as e:
    print("Error starting ngrok tunnel:", str(e))
    print("\nNote: You can get a free ngrok auth token at https://ngrok.com and run:")
    print("  ngrok config add-authtoken <YOUR_TOKEN>")
