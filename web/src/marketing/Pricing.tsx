import { Container, Faq, PRICING_FAQ, PricingCards, SectionTitle } from './sections'

export default function Pricing() {
  return (
    <>
      <section className="py-16 md:py-[100px]">
        <Container>
          <SectionTitle
            title={<span className="text-[40px] md:text-[52px]">Pricing that pays for itself</span>}
            sub="Free for creators. One simple monthly plan for venues, agreed together on a short call."
            className="mb-8"
          />
          <PricingCards toggle />
        </Container>
      </section>
      <section className="bg-soft py-20 md:py-[110px]">
        <Container><Faq items={PRICING_FAQ} /></Container>
      </section>
    </>
  )
}
