# Model Fix & Documentation Roadmap

This roadmap outlines the priority for auditing, fixing circular dependencies, and enhancing Swagger documentation for all entities in the `commerce-api`.

## Phase 1: Core Foundation (In Progress)
These entities define the basic identity and structural boundaries of the marketplace.

- [x] **Settings**: Global site-wide configuration.
- [x] **Shops**: Vendor identities and shop-specific metadata.
- [x] **Types**: High-level marketplace types (e.g., Grocery vs. Furniture).

## Phase 2: Catalog & Discovery (High Priority)
The heart of the e-commerce experience. Fixing these ensures users can browse and search effectively.

- [x] **Products**: The most complex entity with many relations (Attributes, Categories, Tags).
- [x] **Categories**: Hierarchical organizational structure.
- [x] **Attributes**: Variations like size, color, or material.
- [x] **Tags**: Searchable keywords for products.

## Phase 3: Transactional Core (Medium-High Priority)
Essential for the checkout flow and accurate calculations.

- [x] **Orders**: Core transaction record.
- [x] **Shippings**: Delivery methods and costs.
- [x] **Taxes**: Calculation rules.
- [x] **Coupons**: Discount logic.

## Phase 4: User & Social (Medium Priority)
Personalization and trust-building features.

- [x] **Users**: Customer and Staff identity.
- [x] **Addresses**: Shipping and Billing locations.
- [x] **Reviews & Questions**: User-generated content and feedback.

## Phase 5: Administrative & Financial (Lower Priority)
Post-purchase and internal management tools.

- [x] **Refunds**: Return processing.
- [x] **Withdraws**: Vendor payout management.
- [x] **Analytics**: Dashboard data.

---

## Strategy for each Entity
For every item in this roadmap, we will perform the following "Gold Standard" fix:
1. **Audit Interface**: Match Backend Entity fields with UI (Next.js) types.
2. **Swagger Enhancement**: Add `@ApiProperty` with descriptions and real-world examples.
3. **Circular Fix**: Use `() => Class` lazy resolvers to prevent startup crashes.
4. **DTO Alignment**: Ensure `Create`/`Update` DTOs correctly expose required fields (like `owner_id`).
5. **Documentation**: Create a dedicated `[ENTITY]_ENTITY.md` guide.
