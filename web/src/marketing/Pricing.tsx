import { useT } from '@/lib/i18n'
import { Container, Faq, PricingCards, SectionTitle } from './sections'

export default function Pricing() {
  const t = useT()
  return (
    <>
      <section className="py-16 md:py-[100px]">
        <Container>
          <SectionTitle
            title={<span className="text-[40px] md:text-[52px]">{t.home.pricingTitle}</span>}
            sub={t.home.pricingSub}
            className="mb-8"
          />
          <PricingCards toggle />
        </Container>
      </section>
      <section className="bg-soft py-20 md:py-[110px]">
        <Container><Faq items={t.faq.pricing} /></Container>
      </section>
    </>
  )
}
