import json
import urllib.request
import os
import re

json_file = r"C:/Users/dalin/.gemini/antigravity/brain/6ae1fd5a-e68e-419d-b0fa-9d5a83a4970b/.system_generated/steps/12/output.txt"
assets_dir = "assets/images"
html_dir = "stitch_html"

os.makedirs(assets_dir, exist_ok=True)
os.makedirs(html_dir, exist_ok=True)

with open(json_file, 'r', encoding='utf-8') as f:
    data = json.load(f)

for screen in data.get('screens', []):
    title = screen.get('title', 'Unknown')
    # Sanitize title for filename
    safe_title = re.sub(r'[^a-zA-Z0-9]+', '_', title).lower().strip('_')
    
    screenshot = screen.get('screenshot', {})
    if screenshot and screenshot.get('downloadUrl'):
        img_url = screenshot.get('downloadUrl')
        img_path = os.path.join(assets_dir, f"{safe_title}.png")
        print(f"Downloading image for {title}...")
        try:
            urllib.request.urlretrieve(img_url, img_path)
        except Exception as e:
            print(f"Failed to download image for {title}: {e}")
            
    html_code = screen.get('htmlCode', {})
    if html_code and html_code.get('downloadUrl'):
        html_url = html_code.get('downloadUrl')
        html_path = os.path.join(html_dir, f"{safe_title}.html")
        print(f"Downloading HTML for {title}...")
        try:
            urllib.request.urlretrieve(html_url, html_path)
            # Read and replace some generic things if needed, but it's just for reference
        except Exception as e:
            print(f"Failed to download HTML for {title}: {e}")

print("Download complete.")
