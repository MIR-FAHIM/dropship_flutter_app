/// The words of the activity report. Keep them the same as the web's
/// activityReportText.jsx. {who} = people by type, {whoEvents} = times by type,
/// {n} = times, {people} = number of people, [one|many] follows {n}.
const activitySentences = <String, (String bn, String en)>{
  'site_visits': (
    'লগইন ছাড়া {n} জন ওয়েবসাইট দেখেছে',
    '{n} [visitor|visitors] opened the website without login',
  ),
  'registration_failed': (
    'রেজিস্ট্রেশন করতে গিয়ে {n} বার সমস্যা হয়েছে',
    '{n} registration [try|tries] failed',
  ),
  'product_searches': (
    '{who} {n} বার প্রোডাক্ট বা ক্যাটাগরি খুঁজেছে',
    '{who} searched products or picked a category {n} [time|times]',
  ),
  'favourites': (
    '{who} {n}টি প্রোডাক্ট পছন্দের তালিকায় রেখেছে',
    '{who} added {n} [product|products] to favourites',
  ),
  'product_downloads': (
    '{who} {n} বার প্রোডাক্টের ছবি, ভিডিও বা লেখা নিয়েছে',
    '{who} took product photos, videos or texts {n} [time|times]',
  ),
  'checkout_tries': (
    '{who} {n} বার কুইক অর্ডার থেকে চেকআউটে গেছে',
    '{who} went to checkout from quick order {n} [time|times]',
  ),
  'reviews_written': (
    '{who} {n}টি রিভিউ লিখেছে',
    '{who} wrote {n} [review|reviews]',
  ),
  'claude_connected': (
    '{who} Claude AI যুক্ত করেছে',
    '{who} connected Claude AI',
  ),
  'claude_used': (
    '{who} Claude দিয়ে তথ্য দেখেছে',
    '{who} asked Claude about ResellerBrain',
  ),
  'facebook_pages_connected': (
    '{who} {n}টি Facebook পেজ যুক্ত করেছে',
    '{who} connected {n} Facebook [page|pages]',
  ),
  'facebook_posts': (
    '{who} Facebook-এ {n}টি পোস্ট দিয়েছে',
    '{who} made {n} Facebook [post|posts]',
  ),
  'websites_connected': (
    '{who} নিজের ওয়েবসাইট যুক্ত করেছে (API)',
    '{who} connected their own website (API)',
  ),
  'take_care_forms': (
    '{who} Take Care ফর্ম জমা দিয়েছে',
    '{who} sent the Take Care form',
  ),
  'campaign_answers': (
    '{who} {n}টি ক্যাম্পেইন প্রোডাক্টে উত্তর দিয়েছে',
    '{who} answered about {n} campaign [product|products]',
  ),
  'videos_watched': (
    '{who} {n} বার ভিডিও দেখেছে',
    '{who} played videos {n} [time|times]',
  ),
  'referral_shares': (
    '{who} {n} বার রেফারেল লিংক কপি বা শেয়ার করেছে',
    '{who} copied or shared the referral link {n} [time|times]',
  ),
  'team_joins': (
    '{who} রেফার করে {n} জন নতুন ড্রপশিপার এনেছে',
    '{who} brought in {n} new [dropshipper|dropshippers] by referral',
  ),
  'feed_activity': (
    '{who} Facebook কনটেন্টে {n}টি কমেন্ট বা রিঅ্যাকশন দিয়েছে',
    '{who} left {n} [comment or reaction|comments or reactions] on content posts',
  ),
  'panel_pages': (
    '{who} প্যানেলে মোট {n}টি পেজ খুলেছে',
    '{who} opened {n} panel [page|pages]',
  ),
  'panel_actions': (
    '{who} প্যানেলের অন্য বাটনে {n} বার ক্লিক করেছে',
    '{who} used other panel buttons {n} [time|times]',
  ),
  'hire_requests': (
    '{who} এক্সপার্ট হায়ারের {n}টি রিকোয়েস্ট দিয়েছে',
    '{who} sent {n} hire [request|requests] for experts',
  ),
  'hire_messages': (
    '{who} হায়ারের কাজে {n}টি মেসেজ দিয়েছে',
    '{who} wrote {n} [message|messages] about hired work',
  ),
  'sourcing_requests': (
    '{who} {n}টি প্রোডাক্ট সোর্সিং রিকোয়েস্ট দিয়েছে',
    '{who} sent {n} product sourcing [request|requests]',
  ),
  'marketer_partnerships': (
    '{who} {n} জন নতুন ক্লায়েন্ট পেয়েছে',
    '{who} got {n} new [client|clients]',
  ),
  'marketer_invites': (
    '{who} ড্রপশিপারকে {n}টি আমন্ত্রণ পাঠিয়েছে',
    '{who} sent {n} [invitation|invitations] to dropshippers',
  ),
  'marketer_services': (
    '{who} প্রোফাইলে {n}টি সার্ভিস বা কাজের প্রমাণ যোগ করেছে',
    '{who} added {n} [service or proof|services or proofs] to their profile',
  ),
  'products_added': (
    '{who} {n}টি নতুন প্রোডাক্ট যোগ করেছে',
    '{who} added {n} new [product|products]',
  ),
  'supplier_order_updates': (
    '{who} {n} বার অর্ডারের স্ট্যাটাস বদলেছে',
    '{who} changed order status {n} [time|times]',
  ),
  'went_quiet': (
    'অনেক দিন চুপ থাকায় {n} জন ড্রপশিপার অটো লিড লিস্টে এসেছে',
    '{n} quiet [dropshipper was|dropshippers were] added to the lead list automatically',
  ),
  'whatsapp_chats': (
    'WhatsApp-এ {n}টি চ্যাটে মেসেজ এসেছে',
    'Messages came in {n} WhatsApp [chat|chats]',
  ),
  'payment_accounts': (
    '{who} পেমেন্ট অ্যাকাউন্ট যোগ করেছে',
    '{who} added a payment account',
  ),
  'active_users': (
    '{who} অ্যাপ/ওয়েবসাইট ব্যবহার করেছে',
    '{who} used the app/website',
  ),
  'logins': ('{who} নতুন করে লগইন করেছে', '{who} signed in'),
  'login_wrong_password': (
    '{who} ভুল পাসওয়ার্ডের কারণে লগইন করতে পারেনি (মোট {n} বার চেষ্টা)',
    "{who} couldn't log in due to a wrong password ({n} [try|tries])",
  ),
  'login_unknown_account': (
    'অচেনা ফোন/ইমেইল দিয়ে {n} বার লগইনের চেষ্টা হয়েছে',
    '{n} login [try|tries] with a phone/email that has no account',
  ),
  'login_blocked': (
    '{who} অ্যাকাউন্ট নিষ্ক্রিয় বা অনুমোদন বাকি থাকায় লগইন করতে পারেনি',
    "{who} couldn't log in because the account is inactive or waiting for approval",
  ),
  'password_changed': (
    '{who} নিজের পাসওয়ার্ড পরিবর্তন করেছে',
    '{who} changed their password',
  ),
  'password_reset': (
    '{who} পাসওয়ার্ড রিসেট করেছে (OTP / অ্যাডমিন)',
    '{who} had their password reset (OTP / admin)',
  ),
  'registrations': ('{who} রেজিস্ট্রেশন করেছে', '{who} registered'),
  'product_clicks': (
    'সব ইউজার মিলে {n} বার প্রোডাক্টে ক্লিক করেছে ({whoEvents})',
    'All users clicked on products {n} [time|times] ({whoEvents})',
  ),
  'cart_adds': (
    '{who} কার্টে {n}টি পণ্য যোগ করেছে',
    '{who} added {n} [product|products] to cart',
  ),
  'orders_placed': (
    '{who} {n}টি অর্ডার করেছে',
    '{who} placed {n} [order|orders]',
  ),
  'order_failed': (
    '{who} কোনো সমস্যার কারণে অর্ডার করতে পারেনি ({n} বার)',
    "{who} couldn't place an order due to an error ({n} [time|times])",
  ),
  'landing_pages_created': (
    '{who} {n}টি ল্যান্ডিং পেজ বানিয়েছে',
    '{who} made {n} landing [page|pages]',
  ),
  'landing_page_orders': (
    'ল্যান্ডিং পেজ থেকে {n}টি অর্ডার এসেছে ({people} জনের পেজে)',
    "{n} [order|orders] came from landing pages ({people} sellers' pages)",
  ),
  'dropshipper_leads': (
    '{n}টি ড্রপশিপার লিড তৈরি হয়েছে',
    '{n} dropshipper [lead|leads] created',
  ),
  'supplier_leads': (
    '{n}টি সাপ্লায়ার লিড তৈরি হয়েছে',
    '{n} supplier [lead|leads] created',
  ),
  'ecommerce_leads': (
    '{n}টি ইকমার্স ওয়েবসাইট লিড এসেছে',
    '{n} ecommerce website [lead|leads] came in',
  ),
  'contact_clicks': (
    '{who} ResellerBrain-এর সাথে যোগাযোগ করেছে (WhatsApp / কল / ইমেইল / ফর্ম)',
    '{who} contacted ResellerBrain (WhatsApp / call / email / form)',
  ),
  'support_tickets': (
    '{who} {n}টি সাপোর্ট টিকিট দিয়েছে',
    '{who} opened {n} support [ticket|tickets]',
  ),
  'kyc_uploads': (
    '{who} KYC ডকুমেন্ট আপলোড করেছে',
    '{who} uploaded KYC documents',
  ),
  'wallet_topups': (
    '{who} {n}টি ওয়ালেট রিচার্জ রিকোয়েস্ট দিয়েছে',
    '{who} sent {n} wallet top-up [request|requests]',
  ),
  'withdraw_requests': (
    '{who} {n}টি উইথড্র রিকোয়েস্ট দিয়েছে',
    '{who} sent {n} withdraw [request|requests]',
  ),
};

/// Short names for the points list and the chart.
const activityNames = <String, (String bn, String en)>{
  'site_visits': (
    'ওয়েবসাইট ভিজিটর (লগইন ছাড়া)',
    'Website visitor (no login)',
  ),
  'active_users': (
    'দিনে অ্যাপ/ওয়েবসাইট ব্যবহার',
    'Used the app/website that day',
  ),
  'logins': ('লগইন', 'Login'),
  'registrations': ('রেজিস্ট্রেশন', 'Registration'),
  'product_clicks': ('প্রোডাক্ট ডিটেইলস দেখা', 'Product details click'),
  'product_searches': (
    'প্রোডাক্ট/ক্যাটাগরি খোঁজা',
    'Product or category search',
  ),
  'favourites': ('পছন্দের তালিকায় রাখা', 'Added to favourites'),
  'product_downloads': (
    'প্রোডাক্টের ছবি/ভিডিও/লেখা নেওয়া',
    'Took product photo/video/text',
  ),
  'cart_adds': ('কার্টে যোগ', 'Added to cart'),
  'checkout_tries': ('চেকআউটে যাওয়া', 'Went to checkout'),
  'orders_placed': ('অর্ডার', 'Order'),
  'landing_pages_created': ('ল্যান্ডিং পেজ বানানো', 'Landing page made'),
  'landing_page_orders': ('ল্যান্ডিং পেজের অর্ডার', 'Landing page order'),
  'reviews_written': ('রিভিউ', 'Review'),
  'claude_connected': ('Claude যুক্ত করা', 'Claude connected'),
  'claude_used': ('Claude ব্যবহার', 'Claude used'),
  'facebook_pages_connected': (
    'Facebook পেজ যুক্ত করা',
    'Facebook page connected',
  ),
  'facebook_posts': ('Facebook পোস্ট', 'Facebook post'),
  'websites_connected': ('নিজের ওয়েবসাইট যুক্ত করা', 'Own website connected'),
  'take_care_forms': ('Take Care ফর্ম', 'Take Care form'),
  'campaign_answers': (
    'ক্যাম্পেইন প্রোডাক্টে উত্তর',
    'Campaign product answer',
  ),
  'videos_watched': ('ভিডিও দেখা', 'Video played'),
  'referral_shares': ('রেফারেল লিংক শেয়ার', 'Referral link shared'),
  'team_joins': ('রেফারে নতুন ড্রপশিপার', 'New dropshipper by referral'),
  'feed_activity': ('কনটেন্টে কমেন্ট/রিঅ্যাকশন', 'Content comment or reaction'),
  'hire_requests': ('এক্সপার্ট হায়ার রিকোয়েস্ট', 'Hire request'),
  'hire_messages': ('হায়ারে মেসেজ', 'Hire message'),
  'sourcing_requests': ('সোর্সিং রিকোয়েস্ট', 'Sourcing request'),
  'marketer_partnerships': (
    'মার্কেটারের নতুন ক্লায়েন্ট',
    'Marketer got a client',
  ),
  'marketer_invites': ('মার্কেটারের আমন্ত্রণ', 'Marketer invitation'),
  'marketer_services': (
    'মার্কেটারের সার্ভিস/প্রমাণ',
    'Marketer service or proof',
  ),
  'products_added': ('সাপ্লায়ারের নতুন প্রোডাক্ট', 'Supplier added a product'),
  'supplier_order_updates': (
    'সাপ্লায়ারের অর্ডার আপডেট',
    'Supplier order update',
  ),
  'dropshipper_leads': ('ড্রপশিপার লিড', 'Dropshipper lead'),
  'supplier_leads': ('সাপ্লায়ার লিড', 'Supplier lead'),
  'ecommerce_leads': ('ইকমার্স ওয়েবসাইট লিড', 'Ecommerce website lead'),
  'contact_clicks': ('যোগাযোগ বাটনে ক্লিক', 'Contact button click'),
  'whatsapp_chats': ('WhatsApp চ্যাট', 'WhatsApp chat'),
  'support_tickets': ('সাপোর্ট টিকিট', 'Support ticket'),
  'kyc_uploads': ('KYC আপলোড', 'KYC upload'),
  'payment_accounts': ('পেমেন্ট অ্যাকাউন্ট যোগ', 'Payment account added'),
  'wallet_topups': ('ওয়ালেট রিচার্জ', 'Wallet top-up'),
  'withdraw_requests': ('উইথড্র রিকোয়েস্ট', 'Withdraw request'),
};
