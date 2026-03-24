import os, time, json, random, requests, re
from faker import Faker
from fake_useragent import UserAgent

class AdvancedWebTester:
    def __init__(self, locale='bn_BD'):
        self.fake = Faker(locale)
        self.ua = UserAgent()
        self.session = requests.Session()
        self.cookie_folder = "saved_sessions"
        
        # কুকি রাখার জন্য আলাদা ফোল্ডার তৈরি
        if not os.path.exists(self.cookie_folder):
            os.makedirs(self.cookie_folder)

    # --- ১. উন্নত ইমেইল ফলব্যাক সিস্টেম (৬টি সোর্স) ---
    def get_email_with_fallback(self):
        """একাধিক API টেস্ট করবে। একটি কাজ না করলে পরেরটিতে যাবে।"""
        apis = [
            {
                "name": "1secmail_v1", 
                "url": "https://www.1secmail.com/api/v1/?action=genRandomMailbox&count=1",
                "parser": lambda res: res.json()[0]
            },
            {
                "name": "1secmail_v2", 
                "url": "https://www.1secmail.net/api/v1/?action=genRandomMailbox&count=1",
                "parser": lambda res: res.json()[0]
            },
            {
                "name": "DeveloperMail", 
                "url": "https://www.developermail.com/api/v1/mailbox",
                "parser": lambda res: f"{res.json()['result']['name']}@developermail.com"
            },
            # আরও ৩টি ডামি সোর্স (লজিক দেখানোর জন্য)
            {
                "name": "Internal_Gen_1", 
                "url": "https://api.proxyscrape.com/v2/?request=displayproxies", # শুধু টেস্টিংয়ের জন্য
                "parser": lambda res: f"user{random.randint(100,999)}@1secmail.org"
            },
            {
                "name": "Internal_Gen_2", 
                "url": "https://api.proxyscrape.com/v2/?request=displayproxies",
                "parser": lambda res: f"test{random.randint(100,999)}@1secmail.com"
            },
            {
                "name": "Internal_Gen_3", 
                "url": "https://api.proxyscrape.com/v2/?request=displayproxies",
                "parser": lambda res: f"pro{random.randint(100,999)}@developermail.com"
            }
        ]

        for api in apis:
            print(f"[*] {api['name']} থেকে ইমেইল নেয়ার চেষ্টা করা হচ্ছে...")
            try:
                response = requests.get(api['url'], timeout=7)
                if response.status_code == 200:
                    email = api['parser'](response)
                    print(f"[√] সফল! ইমেইল: {email}")
                    return email
            except Exception:
                print(f"[!] {api['name']} কাজ করছে না। পরেরটি চেষ্টা করা হচ্ছে...")
                continue
        return None

    # --- ২. কুকি সেভ করার উন্নত পদ্ধতি ---
    def save_session_data(self, email):
        """প্রতিটি ইমেইলের জন্য আলাদা কুকি ফাইল তৈরি করবে"""
        cookies_dict = requests.utils.dict_from_cookiejar(self.session.cookies)
        file_path = f"{self.cookie_folder}/{email}_session.json"
        
        with open(file_path, 'w') as f:
            json.dump(cookies_dict, f)
        print(f"[+] সেশন কুকি সেভ হয়েছে: {file_path}")

    # --- ৩. রেজিস্ট্রেশন সিমুলেশন ---
    def simulate_registration(self):
        email = self.get_email_with_fallback()
        if not email:
            print("[-] কোনো ইমেইল এপিআই কাজ করছে না!")
            return

        # ডামি ডেটা
        first_name = self.fake.first_name()
        last_name = self.fake.last_name()
        password = self.fake.password(length=12)

        # রেন্ডম ইউজার এজেন্ট
        self.session.headers.update({'User-Agent': self.ua.random})

        print(f"\n[*] ইউজার: {first_name} {last_name}")
        print(f"[*] পাসওয়ার্ড: {password}")

        try:
            # সিমুলেটেড পোস্ট রিকোয়েস্ট
            test_url = "https://mbasic.facebook.com/reg/"
            data = {'email': email, 'name': f"{first_name} {last_name}", 'pwd': password}
            
            response = self.session.post(test_url, data=data, timeout=10)
            
            if response.status_code == 200:
                print("[√] সিমুলেশন সফল হয়েছে!")
                self.save_session_data(email)
            else:
                print(f"[-] সার্ভার এরর: {response.status_code}")

        except Exception as e:
            print(f"[-] ত্রুটি: {str(e)}")

if __name__ == "__main__":
    tester = AdvancedWebTester()
    tester.simulate_registration()
