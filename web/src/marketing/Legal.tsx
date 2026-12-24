import { Button } from '@/components/ui'
import { Container } from './sections'
import { useI18n } from '@/lib/i18n'

const TERMS: [string, React.ReactNode][] = [
  ['1. What WeCollab Is', <>
    <p>WeCollab is an online platform that connects local businesses ("Businesses") with content creators ("Creators") in Baku. Businesses post deals offering a free product, service, or stay in exchange for content (photos, videos, or reviews). Creators apply to deals and, if selected, produce content for the Business.</p>
    <p>WeCollab provides the technology, matching, and communication tools that connect Businesses and Creators. WeCollab is not a party to any agreement between a Business and a Creator, does not guarantee the outcome of any deal, and does not process payments between Businesses and Creators.</p>
  </>],
  ['2. Eligibility', <p>You must be at least 18 years old to create an account. By registering, you confirm that all information you provide is accurate and that you have the authority to act on behalf of any business you represent.</p>],
  ['3. Accounts', <p>You are responsible for maintaining the confidentiality of your account credentials and for all activity under your account. Notify us immediately if you suspect unauthorized use of your account.</p>],
  ['4. Business Accounts and Subscriptions', <>
    <p>Businesses pay a flat monthly subscription fee to post unlimited deals. WeCollab does not charge commission on individual deals.</p>
    <p>Subscription fees are billed monthly or yearly as specified at signup and are non-refundable except as required by law.</p>
    <p>You may cancel your subscription at any time; cancellation takes effect at the end of the current billing period. During the pre-launch period, accounts may be offered free of charge until the stated launch date. You will be notified before any charge is applied and may cancel before that date at no cost.</p>
  </>],
  ['5. Creator Accounts', <p>Creator accounts are free. To apply to deals, Creators must complete a verification process, including confirming ownership of a public social media account. WeCollab reserves the right to approve, reject, or remove any Creator profile at its discretion.</p>],
  ['6. Deals', <>
    <p>A "deal" is an offer posted by a Business describing what is being provided (product, service, or stay) and what content is requested in return.</p>
    <p>Creators apply to deals; Businesses choose which applicants to work with.</p>
    <p>Once a Business and Creator agree to collaborate, the terms of that specific exchange (what is provided, what content is expected, deadlines) are between the Business and the Creator. WeCollab is not responsible for enforcing or mediating these arrangements.</p>
    <p>WeCollab does not guarantee that any deal will receive applicants, that any Creator will deliver content, or that any content will meet a Business's expectations.</p>
  </>],
  ['7. Content and Intellectual Property', <ul>
    <li>Creators retain ownership of the content they produce, unless otherwise agreed directly with the Business.</li>
    <li>By participating in a deal, Creators grant the Business a license to use the resulting content for the purposes agreed between them (e.g., reposting, sharing).</li>
    <li>Businesses seeking full usage rights (including use in paid advertising) beyond standard sharing should agree to this explicitly with the Creator.</li>
    <li>WeCollab does not claim ownership of any content created through the Platform.</li>
  </ul>],
  ['8. Prohibited Conduct', <>
    <p>You agree not to:</p>
    <ul>
      <li>Provide false or misleading information about yourself or your business</li>
      <li>Use the Platform for any illegal purpose</li>
      <li>Harass, threaten, or abuse other users</li>
      <li>Attempt to circumvent the Platform to avoid fees</li>
      <li>Post content or deals that are fraudulent, deceptive, or violate the rights of others</li>
    </ul>
  </>],
  ['9. Disclaimers', <p>The Platform is provided "as is." WeCollab makes no warranties about the reliability, availability, or outcome of any deal, Creator, or Business interaction. Businesses and Creators interact with each other at their own risk.</p>],
  ['10. Contact', <p>Questions about these Terms can be sent to hello@wecollab.az or via WhatsApp at +994 50 380 2034.</p>],
]

const PRIVACY: [string, React.ReactNode][] = [
  ['1. Information We Collect', <ul>
    <li>Account details: name, email address, phone number and password.</li>
    <li>Business details: company name, category, locations, opening hours and billing information.</li>
    <li>Creator details: connected social profiles and public audience statistics.</li>
    <li>Usage data: pages visited, actions taken and device information.</li>
  </ul>],
  ['2. How We Use Information', <p>We use your information to operate the Platform, match Businesses with Creators, process subscriptions, send service notifications, provide support and improve WeCollab.</p>],
  ['3. Sharing', <p>Business profiles and campaigns are visible to Creators. Creator contact details are only shared with a Business after an application is accepted. We do not sell personal data. We share data with service providers (hosting, email, payments) only as needed to run the Platform.</p>],
  ['4. Data Retention', <p>We keep your data while your account is active. When you delete your account, we delete or anonymise your personal data within 30 days, except where we must keep it for legal or accounting reasons.</p>],
  ['5. Your Rights', <p>You can access, correct or delete your data from Settings at any time, or contact us to exercise any other right under applicable law.</p>],
  ['6. Security', <p>We use encryption in transit, hashed passwords and access controls to protect your information.</p>],
  ['7. Contact', <p>Questions about this Privacy Policy can be sent to hello@wecollab.az.</p>],
]

export default function Legal({ kind }: { kind: 'terms' | 'privacy' }) {
  const sections = kind === 'terms' ? TERMS : PRIVACY
  const { lang, t } = useI18n()
  return (
    <>
      <section className="bg-soft py-20 md:py-[90px]">
        <Container><h1 className="text-center text-[40px] tracking-[-0.035em] text-ink md:text-[52px]">{kind === 'terms' ? t.footer.terms : t.footer.privacy}</h1></Container>
      </section>
      <article lang="en" className="prose-article mx-auto max-w-[880px] px-5 py-16 md:py-[90px]">
        {lang !== 'en' && <p className="!text-[13px]">{t.legal.englishOnly}</p>}
        <p className="!text-[13px]">Last Update: July 22, 2026</p>
        <p>
          {kind === 'terms'
            ? 'Welcome to WeCollab. These Terms of Service ("Terms") govern your access to and use of the WeCollab website, mobile application, and related services (collectively, the "Platform"). By creating an account or using the Platform, you agree to these Terms. If you do not agree, please do not use the Platform.'
            : 'This Privacy Policy explains how WeCollab collects, uses and protects your personal information when you use the Platform.'}
        </p>
        {sections.map(([h, body]) => (
          <section key={h}>
            <h2>{h}</h2>
            {body}
          </section>
        ))}
        <Button className="mt-4" onClick={() => { location.href = 'mailto:hello@wecollab.az' }}>{t.faq.contact}</Button>
      </article>
    </>
  )
}
