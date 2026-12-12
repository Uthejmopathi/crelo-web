#!/usr/bin/env ruby
# frozen_string_literal: true

# Builds legal/*.html from config/operator.yml
# Usage: ruby scripts/generate.rb

require 'fileutils'
require 'yaml'
require 'cgi'

ROOT = File.expand_path('..', __dir__)
CFG = YAML.load_file(File.join(ROOT, 'config/operator.yml'))
UPDATED = Time.now.strftime('%B %-d, %Y')
VERSION = Time.now.strftime('%Y-%m-%d')

def esc(text)
  CGI.escapeHTML(text.to_s)
end

def incomplete?
  values = [
    CFG['legal_name'], CFG['support_email'], CFG['governing_law'], CFG['public_base_url']
  ] + Array(CFG['address_lines'])
  values.any? { |v| v.to_s.start_with?('REPLACE_') || v.to_s.strip.empty? }
end

def contact_block
  ([CFG['legal_name']] + Array(CFG['address_lines']) + ["Email: #{CFG['support_email']}"]).join("\n")
end

def paragraphs(*chunks)
  chunks.flatten.map do |c|
    if c.is_a?(Array)
      '<ul>' + c.map { |item| "<li>#{esc(item)}</li>" }.join + '</ul>'
    else
      '<p>' + esc(c).gsub("\n", '<br>') + '</p>'
    end
  end.join("\n")
end

def section(title, *body)
  "<h2>#{esc(title)}</h2>\n#{paragraphs(*body)}"
end

product = CFG['product_name'] || 'Crelo'
legal = CFG['legal_name']
email = CFG['support_email']
law = CFG['governing_law']

privacy = [
  section('Overview',
    "#{product} is a collaboration platform only: it helps creators and brands discover each other, match, message and record collaborations. It is not a bank, escrow, payment processor, talent agency, employer or guarantor of any deal.",
    "#{product} is still under active development. Features and this Privacy Policy may change as we ship updates. We will revise the date below when we do.",
    "We do not sell your personal data. #{product} does not show advertising in the app and does not include third-party advertising or analytics tracking SDKs.",
    "#{product} is for people aged 18 and over and is operated by #{legal}, an early-stage individual startup (not an incorporated company)."),
  section('Information you give us',
    'Account: email address, password (processed by our authentication provider; we do not store passwords in readable form), and name.',
    'Creator profile: alias, bio, category, country, rate range, platforms and audience bands, optional real name, contact email, time zone, pasted social profile or content links (for example Instagram, TikTok or YouTube URLs), captions, and portfolio descriptions.',
    'Photos and videos: profile pictures, brand logos, portfolio samples, chat attachments, campaign reference files, deliverable files, and optional screenshots attached to reports or support requests. Files are stored in private cloud storage for app functionality only.',
    'Brand workspace: workspace name, industry, website, role, location and description.',
    'Activity: campaigns, applications, matches, messages (including attachments), offers, agreements, submissions, bookmarks, blocks, reports, support requests and notification preferences.',
    "The mobile apps do not currently offer a Connect Instagram or Connect YouTube button that signs you into those services inside #{product}. Social links are ordinary web links you paste."),
  section('Information collected automatically',
    'Our hosting and backend provider (Supabase) processes technical data needed to run the service, such as IP address, device and request logs, and authentication tokens stored on your device. We do not use this data for advertising or cross-app tracking.',
    'If you enable Face ID or Touch ID, biometric checks stay on your device. We never receive biometric templates.'),
  section('Anonymity and who can see what',
    'Before both sides accept a match, others see only public profile fields (for example creator alias, bio, category, rates and audience bands; brands may appear by alias unless they choose to show a name on a public campaign).',
    'Real name, contact email, time zone, social links, photos, logos, portfolio media and other private materials are shown only to the counterpart of an accepted match (or under campaign visibility rules for campaign assets). Chat attachments are visible only to participants in that conversation.',
    'Anonymity is a product feature, not a guarantee that you cannot be recognised from content you choose to publish.'),
  section('How we use information',
    [
      'To create and operate accounts, profiles, matching, messaging, offers and agreements.',
      'To store and deliver media you upload so authorised counterparts can view it.',
      'To send in-app notifications you have not disabled.',
      'To review reports and enforce safety rules.',
      'To secure and maintain the service.'
    ]),
  section('Sharing',
    'We do not sell your personal data.',
    'We share information only as needed to run the platform: with the other party to a match you both accepted; with our service provider Supabase (database, auth, storage, realtime); and with authorities when required by law.',
    "Opening a social link leaves #{product} and is subject to that platform’s own terms."),
  section('Retention and deletion',
    'You may delete your account in the app (Settings → Account → Delete account) when you have no agreements in progress.',
    'On deletion we remove or anonymise your login and profile data where described in the product, and remove your own profile media, portfolio and campaign reference files where possible. Records the other party still needs (for example completed agreements, delivered work, and shared messages including attachments) may remain visible to them with your identity removed. Provider backups may take additional time to expire.'),
  section('Security',
    'We use encrypted transport and access rules so users can read only what they are permitted to see. No system is perfectly secure.'),
  section('Children',
    "#{product} is not for anyone under 18. Contact #{email} if you believe a minor has an account."),
  section('Your choices',
    "You can edit your profile, control discoverability and notifications, block users, and delete your account in the app. For other requests, email #{email}."),
  section('Changes and contact',
    "#{product} is under development, so this Privacy Policy may change. We will update the date below and may notice significant changes in the app.",
    "Privacy contact:\n#{contact_block}")
].join("\n")

terms = [
  section('Important notice',
    'These Terms are a product agreement for using Crelo. They are not legal advice. No website terms can eliminate every legal risk for an operator or an individual. Have qualified counsel review this document for your jurisdiction, entity structure, and insurance before you rely on it.',
    "#{legal} is the operating name for #{product}. It is currently an early-stage individual startup and is not an incorporated company. Operator contact details may be updated as the project is organized.",
    "These Terms are between you and #{legal} (“we”, “us”, “Operator”). Operating as an individual can leave personal assets exposed; forming an appropriate entity and obtaining insurance are decisions for the Operator and counsel."),
  section('Agreement',
    "By creating an account or using #{product} you confirm you are at least 18 and agree to these Terms, the Privacy Policy and the Community Guidelines. If you do not agree, do not use #{product}."),
  section('The service — collaboration platform only',
    "#{product} is only a collaboration platform: software and hosting so brands, agencies, creators and influencers can discover each other, match, message, exchange offers and record collaborations.",
    'We are not a party to any agreement between users. We are not an employer, agent, broker, escrow, bank, payment processor, talent manager or marketplace that settles money between users.',
    "Until we clearly enable in-app payments in a future update and update these Terms, #{product} does not process, hold, receive or transmit payments for collaborations."),
  section('Payments and money',
    "Today #{product} does not support in-app payments. We do not process, hold, receive, guarantee or refund money for collaborations.",
    "Any payment arranged outside #{product} (bank transfer, PayPal, cash, another app, or any other method) is solely between the people who make that payment. Those arrangements are outside our service and outside our responsibility. We are not liable for non-payment, late payment, chargebacks, fraud, taxes, fees or any other money-related issue arising from off-platform payments.",
    'Amounts shown in offers or agreements are only records of what users typed — not money we handle. If we later add in-app payments, we will update these Terms when that feature launches.'),
  section('Accounts',
    'Provide accurate information, keep credentials secure, and notify us of unauthorised access. You are responsible for activity under your account. Do not impersonate others.'),
  section('Matching and identity',
    'Profiles stay anonymous until both sides accept a match. After acceptance, identity details may be revealed as described in the Privacy Policy. Do not misuse another person’s details or attempt to identify or contact people who have not matched with you.'),
  section('No verification of brands, agencies or influencers',
    "We do not currently scrutinise, background-check, license-check, credit-check or otherwise verify brands, agencies, creators or influencers beyond basic account creation and safety tools (such as reports and blocks). An account on #{product} is not an endorsement or certification.",
    'You are solely responsible for deciding whom to work with.'),
  section('Disputes between users',
    'We are not responsible for disputes between influencers/creators and brands, agencies or any other parties — including disputes about deliverables, quality, deadlines, usage rights, payments, reputation or contracts.',
    'Resolve those disputes directly with the other party. You use the platform and deal with other users at your own risk.'),
  section('Your content and licence',
    'You retain ownership of content you submit. You grant us a limited, worldwide, non-exclusive licence to host, store, reproduce, transmit and display that content solely to operate and secure the service. You represent you have all rights needed and that your content complies with these Terms and law. Collaboration usage rights are set only by agreements between users.'),
  section('Acceptable use',
    [
      'No harassment, hate, threats, sexual exploitation, scams, impersonation or illegal activity.',
      'No spam, scraping, reverse engineering, or interfering with the service or other users.',
      'No posting others’ private information without permission.',
      'Disclose paid partnerships as required by law and platform rules.',
      'Do not use the service to circumvent safety, reporting or blocking features.'
    ]),
  section('Moderation, reporting and blocking',
    'You may report content and block users in the app. We may investigate and may remove content, limit features, suspend or terminate accounts, or take other action we reasonably believe is needed to protect users or the service, with or without notice when urgency requires it. We have no obligation to monitor all content.'),
  section('Third-party services and links',
    'The service relies on third parties (including Supabase and app stores). Social links open third-party sites or apps. We are not responsible for third-party services, outages, or their terms.'),
  section('Disclaimers',
    'THE SERVICE IS PROVIDED “AS IS” AND “AS AVAILABLE”. TO THE MAXIMUM EXTENT PERMITTED BY LAW, WE DISCLAIM ALL WARRANTIES, EXPRESS OR IMPLIED, INCLUDING MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, TITLE AND NON-INFRINGEMENT. WE DO NOT WARRANT THAT THE SERVICE WILL BE UNINTERRUPTED, SECURE OR ERROR-FREE, OR THAT ANY USER, BRAND, AGENCY, CREATOR, INFLUENCER, CAMPAIGN OR AGREEMENT WILL BE TRUSTWORTHY, ACCURATE OR SUITABLE.'),
  section('Limitation of liability',
    "TO THE MAXIMUM EXTENT PERMITTED BY LAW, #{legal.upcase} AND ITS OWNERS, OFFICERS, DIRECTORS, EMPLOYEES, CONTRACTORS AND AGENTS WILL NOT BE LIABLE FOR ANY INDIRECT, INCIDENTAL, SPECIAL, CONSEQUENTIAL, EXEMPLARY OR PUNITIVE DAMAGES, OR ANY LOSS OF PROFITS, DATA, GOODWILL OR BUSINESS, OR ANY LOSS ARISING FROM PAYMENTS MADE OUTSIDE THE APP, USER DISPUTES, OR RELIANCE ON ANOTHER USER, ARISING OUT OF OR RELATED TO THE SERVICE OR THESE TERMS, WHETHER BASED ON WARRANTY, CONTRACT, TORT (INCLUDING NEGLIGENCE) OR ANY OTHER LEGAL THEORY, EVEN IF ADVISED OF THE POSSIBILITY.",
    'TO THE MAXIMUM EXTENT PERMITTED BY LAW, OUR TOTAL LIABILITY FOR ALL CLAIMS RELATING TO THE SERVICE OR THESE TERMS WILL NOT EXCEED THE GREATER OF (A) THE AMOUNTS YOU PAID US FOR THE SERVICE IN THE TWELVE MONTHS BEFORE THE CLAIM (CURRENTLY ZERO, BECAUSE THE SERVICE DOES NOT CHARGE PLATFORM FEES) OR (B) ONE HUNDRED U.S. DOLLARS (US$100).',
    'Some places do not allow certain limitations; in those places our liability is limited to the fullest extent allowed.'),
  section('Indemnity',
    "You will defend, indemnify and hold harmless #{legal} and its owners, officers, directors, employees, contractors and agents from and against any claims, damages, losses, liabilities and expenses (including reasonable attorneys’ fees) arising out of or related to: your content; your use of the service; your agreements, payments or disputes with other users; or your breach of these Terms or law."),
  section('Suspension and termination',
    'You may delete your account as described in the Privacy Policy. We may suspend or terminate access if you breach these Terms or if we discontinue the service. Provisions that by nature should survive (including ownership, licences already granted as needed to operate remaining records, disclaimers, liability limits, indemnity and governing law) survive termination.'),
  section('Governing law and disputes',
    "These Terms are governed by the laws of #{law}, excluding conflict-of-law rules. Exclusive venue for disputes lies in the courts located in that place, except that you may have non-waivable consumer rights in your place of residence. You and we waive class actions to the extent permitted by law."),
  section('Under development; changes to these Terms',
    "#{product} is still under development. Features, screens and policies will keep changing. We may update these Terms at any time. We will update the date below and may notify you in the app for material changes. Continued use after the effective date constitutes acceptance of the updated Terms."),
  section('General',
    'If a provision is unenforceable, the rest remains in effect. Failure to enforce a provision is not a waiver. These Terms are the entire agreement regarding the service and supersede prior conflicting terms about the same subject. You may not assign these Terms without our consent; we may assign them in connection with a reorganisation or sale of assets.',
    "Contact:\n#{contact_block}")
].join("\n")

community = [
  section('Be respectful',
    'Treat creators and brands as professionals. Harassment, hate, threats, sexual content and bullying are not allowed.'),
  section('Be honest',
    'Do not impersonate people or brands, post misleading campaigns, or run scams. Disclose paid partnerships clearly.'),
  section('Protect privacy',
    'Never share another person’s private information. Respect that profiles stay anonymous until both sides accept a match.'),
  section('Report and block',
    'Use in-app Report and Block tools. Do not retaliate against someone who reports.'),
  section('Enforcement',
    'We may remove content or restrict accounts that break these guidelines or the Terms.')
].join("\n")

support = [
  section('Contact',
    "In the #{product} app: Profile → Settings → Support. Describe the issue and send. You can also email #{email}. We aim to respond within two business days for ordinary requests."),
  section('Reports and safety',
    'To report a profile, campaign or conversation, open it and choose Report. To stop contact, choose Block.'),
  section('Account deletion',
    'Profile → Settings → Account → Delete account. Deletion may be blocked while agreements are in progress.'),
  section('App stores',
    'For billing related to App Store or Google Play purchases (if any are introduced later), use the store’s support channels for refunds. Platform fees charged by Apple or Google are governed by those stores.'),
  section('Operator',
    contact_block)
].join("\n")

docs = {
  'privacy' => ['Privacy Policy', 'What Crelo collects, who can see it, and how you can delete it.', privacy],
  'terms' => ['Terms of Service', 'Rules for using Crelo as a creator or a brand.', terms],
  'community' => ['Community Guidelines', 'How we keep Crelo safe and respectful.', community],
  'support' => ['Support', 'How to get help with Crelo.', support]
}

layout = <<~HTML
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>%{title} · Crelo</title>
  <meta name="description" content="%{description}">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,500;9..144,600&family=Source+Sans+3:wght@400;600&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="../assets/css/site.css">
</head>
<body>
  <a class="skip" href="#main">Skip to content</a>
  <header class="site-header">
    <div class="wrap bar">
      <a class="brand" href="../index.html">Crelo</a>
      <nav class="nav" aria-label="Primary">
        <a href="../index.html#how">How it works</a>
        <a href="privacy.html">Privacy</a>
        <a href="terms.html">Terms</a>
        <a href="support.html">Support</a>
      </nav>
    </div>
  </header>
  <main id="main" class="legal-page">
    <div class="wrap">
      <nav class="legal-nav" aria-label="Legal">
        <a href="privacy.html"%{privacy_current}>Privacy Policy</a>
        <a href="terms.html"%{terms_current}>Terms of Service</a>
        <a href="community.html"%{community_current}>Community Guidelines</a>
        <a href="support.html"%{support_current}>Support</a>
      </nav>
      <h1>%{heading}</h1>
      <p class="legal-meta">%{summary} Last updated %{updated}. Version %{version}.</p>
      %{warning}
      %{body}
    </div>
  </main>
  <footer class="site-footer">
    <div class="wrap grid">
      <div>
        <a class="brand" href="../index.html">Crelo</a>
        <p>Create. Connect. Grow.</p>
      </div>
      <div>
        <h3>Legal</h3>
        <ul>
          <li><a href="privacy.html">Privacy Policy</a></li>
          <li><a href="terms.html">Terms of Service</a></li>
          <li><a href="community.html">Community Guidelines</a></li>
          <li><a href="support.html">Support</a></li>
        </ul>
      </div>
      <div>
        <h3>Contact</h3>
        <ul>
          <li><a href="mailto:%{email}">%{email}</a></li>
        </ul>
      </div>
    </div>
  </footer>
</body>
</html>
HTML

warn = if incomplete?
  '<div class="warn"><strong>Draft — operator details incomplete.</strong> Replace every <code>REPLACE_</code> value in <code>config/operator.yml</code>, then run <code>ruby scripts/generate.rb</code> before submitting apps or telling the public these pages are final. Have counsel review.</div>'
else
  '<div class="warn">These pages describe Crelo as shipped. They are not a substitute for legal advice. Have counsel review before relying on them.</div>'
end

FileUtils.mkdir_p(File.join(ROOT, 'legal'))
docs.each do |key, (heading, summary, body)|
  currents = { 'privacy' => '', 'terms' => '', 'community' => '', 'support' => '' }
  currents[key] = ' aria-current="page"'
  html = format(layout, {
    title: heading,
    description: esc(summary),
    heading: heading,
    summary: esc(summary),
    updated: UPDATED,
    version: VERSION,
    warning: warn,
    body: body,
    email: esc(email),
    privacy_current: currents['privacy'],
    terms_current: currents['terms'],
    community_current: currents['community'],
    support_current: currents['support']
  })
  File.write(File.join(ROOT, 'legal', "#{key}.html"), html)
end

File.write(File.join(ROOT, 'legal', 'index.html'), File.read(File.join(ROOT, 'legal', 'privacy.html')))

puts incomplete? ? 'Generated legal/*.html (DRAFT — fill config/operator.yml)' : 'Generated legal/*.html (operator details look complete)'
