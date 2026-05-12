# Manual Accessibility Testing Guide - Cart Page

## Quick Test Instructions

### Test 1: Keyboard Navigation (Requirement 11.2)

1. **Navigate to the cart page**: Go to `http://localhost:3000/cart`
2. **Add items to cart** (if empty): Add at least 2 products to your cart
3. **Start keyboard test**: Click in the browser address bar, then press Tab
4. **Expected tab order**:
   - Tab 1: First product image link (should see focus ring)
   - Tab 2: First product title link (should see focus ring)
   - Tab 3: Decrease quantity button (should see focus ring)
   - Tab 4: Increase quantity button (should see focus ring)
   - Tab 5: Remove button (should see red focus ring)
   - Tab 6-10: Second product (same pattern)
   - Tab 11: Checkout button (should see focus ring)

5. **Test keyboard actions**:
   - Focus on increase button, press Enter → quantity should increase
   - Focus on decrease button, press Enter → quantity should decrease
   - Focus on remove button, press Enter → item should be removed
   - Focus on checkout button, press Enter → should navigate to checkout

**✅ PASS CRITERIA**: All elements are focusable, focus rings are visible, and actions work via keyboard

---

### Test 2: Focus Visibility (Requirement 11.4)

1. **Navigate to cart page**: `http://localhost:3000/cart`
2. **Press Tab key** to focus each element
3. **Verify focus indicators**:
   - Product links: Should show brown/tan focus ring (#8B7355)
   - Quantity buttons: Should show brown/tan focus ring (#8B7355)
   - Remove button: Should show red focus ring
   - Checkout button: Should show brown/tan focus ring (#8B7355)
   - All focus rings should have visible offset (gap between element and ring)

**✅ PASS CRITERIA**: Every interactive element shows a clear, visible focus indicator

---

### Test 3: Semantic HTML (Requirement 11.3)

1. **Open browser DevTools**: Right-click → Inspect
2. **Navigate to Elements/Inspector tab**
3. **Verify HTML structure**:
   ```html
   <main>
     <h1>Sepetim</h1>
     <section aria-label="Sepet ürünleri">
       <article> <!-- First cart item -->
       <article> <!-- Second cart item -->
     </section>
     <section aria-label="Sipariş özeti">
       <h2>Sipariş Özeti</h2>
     </section>
   </main>
   ```

4. **Check for**:
   - ✅ `<main>` element wraps the content
   - ✅ `<section>` elements for cart items and summary
   - ✅ `<article>` elements for each cart item
   - ✅ `<button>` elements for all actions (not divs with onClick)

**✅ PASS CRITERIA**: Proper semantic HTML elements are used throughout

---

### Test 4: ARIA Attributes (Requirement 11.1)

1. **Open browser DevTools**: Right-click → Inspect
2. **Inspect each button**:
   - Decrease button: Should have `aria-label="Miktarı azalt"`
   - Increase button: Should have `aria-label="Miktarı artır"`
   - Remove button: Should have `aria-label="[Product Name] ürününü sepetten çıkar"`

3. **Inspect decorative icons**:
   - SVG icons inside buttons: Should have `aria-hidden="true"`
   - Empty cart icon: Should have `aria-hidden="true"`

4. **Inspect quantity controls**:
   - Quantity control wrapper: Should have `role="group" aria-label="Miktar kontrolü"`
   - Quantity display: Should have `aria-live="polite"`

**✅ PASS CRITERIA**: All interactive elements have descriptive ARIA labels, decorative icons are hidden from screen readers

---

### Test 5: Screen Reader Test (Optional but Recommended)

**Windows (NVDA)**:
1. Download NVDA (free): https://www.nvaccess.org/
2. Start NVDA
3. Navigate to cart page
4. Use arrow keys to navigate
5. Verify announcements are clear and descriptive

**Mac (VoiceOver)**:
1. Press Cmd+F5 to enable VoiceOver
2. Navigate to cart page
3. Use VO+Right Arrow to navigate
4. Verify announcements are clear and descriptive

**Expected Announcements**:
- "Sepetim, heading level 1"
- "Sepet ürünleri, section"
- "[Product Name], link"
- "Miktarı azalt, button"
- "2" (quantity, should announce when changed)
- "Miktarı artır, button"
- "[Product Name] ürününü sepetten çıkar, button"
- "Sipariş özeti, section"
- "Siparişi Tamamla, link"

**✅ PASS CRITERIA**: Screen reader announces all elements with clear, descriptive labels

---

### Test 6: Empty Cart State

1. **Clear cart**: Remove all items from cart
2. **Verify empty state**:
   - Should show empty cart icon
   - Should show "Sepetiniz Boş" heading
   - Should show "Alışverişe Başla" button

3. **Test keyboard navigation**:
   - Press Tab to focus "Alışverişe Başla" button
   - Should see focus ring
   - Press Enter to navigate to home page

4. **Inspect in DevTools**:
   - Empty cart icon SVG should have `aria-hidden="true"`
   - Button should have focus styles

**✅ PASS CRITERIA**: Empty state is accessible and keyboard navigable

---

## Quick Pass/Fail Checklist

Use this checklist to quickly verify all requirements:

- [ ] **11.1 ARIA Labels**: All buttons have aria-label attributes
- [ ] **11.1 ARIA Hidden**: Decorative icons have aria-hidden="true"
- [ ] **11.2 Keyboard Nav**: Can navigate entire page with Tab key
- [ ] **11.2 Keyboard Actions**: Can trigger all actions with Enter/Space
- [ ] **11.3 Main Element**: Page uses `<main>` element
- [ ] **11.3 Section Elements**: Cart items and summary use `<section>`
- [ ] **11.3 Article Elements**: Each cart item uses `<article>`
- [ ] **11.3 Button Elements**: All actions use `<button>` (not divs)
- [ ] **11.4 Focus Visible**: All elements show visible focus indicator
- [ ] **11.4 Focus Styles**: Focus rings have adequate contrast and offset

---

## Common Issues to Watch For

❌ **Focus not visible**: Check if focus styles are being overridden by global CSS  
❌ **Tab order wrong**: Check if elements are positioned with absolute/fixed positioning  
❌ **Buttons not working**: Check if onClick is on a div instead of button  
❌ **Screen reader not announcing**: Check if aria-label is missing or empty  

---

## Browser Testing

Test in multiple browsers to ensure consistency:

- [ ] Chrome/Edge (Chromium)
- [ ] Firefox
- [ ] Safari (Mac only)

---

## Result

After completing all tests, document your findings:

**Date Tested**: ___________  
**Tested By**: ___________  
**Browser**: ___________  
**Screen Reader** (if used): ___________  

**Overall Result**: ⬜ PASS / ⬜ FAIL  

**Notes**:
_______________________________________
_______________________________________
_______________________________________
