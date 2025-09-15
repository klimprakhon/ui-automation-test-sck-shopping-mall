*** Settings ***
Library    SeleniumLibrary
Library    JSONLibrary

*** Variables ***
${URL}    http://sck-dojo.ddns.net:8000/product/list


*** Test Cases ***
Buy Five Products With Lineman Shipping and Visa Credit Card
    Entry Website
    Add Five Products to Cart
    Verify Cart Detail
    Click Checkout
    Verify Order Products details
    Verify Order Summary
    Fill in Shipping Information
    Select Shipping Method
    Re-Verify Order Summary
    Select Payment method
    Fill in Credit card details
    Click Pay now

*** Keywords ***
Entry Website
    Open Browser    url=${URL}    browser=chrome

Add Five Products to Cart
    Add Products to Cart from JSON

Verify Cart Detail
    Click Button    locator=id:header-menu-cart-btn
    Check Added Product List
    Element Text Should Be    locator=id:shopping-cart-subtotal-price    expected=฿8,192.16

Click Checkout
    Click Element    locator=id:shopping-cart-checkout-btn

Verify Order Products details
    Check Added Product List

Verify Order Summary
    Element Text Should Be    locator=id:order-summary-subtotal-price    expected=฿8,192.16
    Element Text Should Be    locator=id:order-summary-receive-point-price  expected=81 Points
    Element Text Should Be    locator=id:order-summary-shipping-fee-price  expected=฿50.00
    Element Text Should Be    locator=id:order-summary-total-payment-price  expected=฿8,242.16

Fill in Shipping Information
    Input Text    locator=id:shipping-form-first-name-input    text=John
    Input Text    locator=id:shipping-form-last-name-input    text=Doe
    Input Text    locator=id:shipping-form-address-input    text=Lat Phrao 3 Alley
    Select From List By Label    id:shipping-form-province-select    กรุงเทพมหานคร
    Select From List By Label    id:shipping-form-district-select    เขตจตุจักร
    Select From List By Label    id:shipping-form-sub-district-select   จอมพล
    Element Attribute Value Should Be    locator=id:shipping-form-zipcode-input    attribute=value    expected=10900
    Input Text    locator=id:shipping-form-mobile-input  text=095-654-2174

Select Shipping Method
    Click Element    locator=id:shipping-method-3-card

Re-Verify Order Summary
    Element Text Should Be    locator=id:order-summary-subtotal-price  expected=฿8,192.16
    Element Text Should Be    locator=id:order-summary-receive-point-price  expected=81 Points
    Element Text Should Be    locator=id:order-summary-shipping-fee-price  expected=฿100.00
    Element Text Should Be    locator=id:order-summary-total-payment-price  expected=฿8,292.16

Select Payment method
    Select Radio Button    group_name=payment-method    value=credit-card

Fill in Credit card details
    Input Text    locator=id:payment-credit-form-fullname-input    text=John Doe
    Input Text    locator=id:payment-credit-form-card-number-input   text=4111111111111111
    Input Text    locator=id:payment-credit-form-expiry-input   text=12/30
    Input Text    locator=id:payment-credit-form-cvv-input   text=123
    
Click Pay now
    Click Button    locator=id:payment-now-btn

Add Products to Cart from JSON
    ${products}    Load Json From File    ${CURDIR}/data/01-products.json
    FOR    ${index}    ${product}    IN ENUMERATE    @{products}
        Add A Single Product to Cart    ${product}    ${index+1}
    END

Add A Single Product to Cart
    [Arguments]    ${product_data}    ${count}
    ${locator_id}    Set Variable    product-card-${product_data}[id]

    Wait until Element Is Visible    locator=id:${locator_id}
    Click Element    locator=id:${locator_id}
    Log To Console    Successfully clicked product with ID: ${locator_id}

    Verify Product Details    ${product_data}

    Click add to cart    ${count}
    Back to homepage

Verify Product Details
    [Arguments]    ${product}
    Log To Console    Verifying details for: ${product}[name]

    Wait until Element Is Visible    locator=id:product-detail-product-name
    Element Text Should Be    locator=id:product-detail-product-name    expected=${product}[name]
    Element Text Should Be    locator=id:product-detail-brand   expected=${product}[brand]
    Element Text Should Be    locator=id:product-detail-price-thb  expected=${product}[price_thb]
    Element Text Should Be    locator=id:product-detail-point  expected=${product}[points]

Click add to cart
    [Arguments]    ${total_products}
    Wait Until Element Is Enabled    id:product-detail-add-to-cart-btn
    Click Button    locator=id:product-detail-add-to-cart-btn
    Wait Until Element Contains    locator=id:header-menu-cart-badge    text=${total_products}

Back to homepage
    Click Element    locator=id:header-logo
    Wait until Element Is Visible    locator=id:product-card-1
    Capture Page Screenshot

Check Added Product List
    ${products}    Load Json From File    ${CURDIR}/data/01-products.json
    FOR    ${product}    IN    @{products}
        Verify Each Product Detail    ${product}
    END

Verify Each Product Detail
    [Arguments]    ${product_data}
    ${locator_name}    Set Variable    product-${product_data}[id]-name
    ${locator_price}    Set Variable    product-${product_data}[id]-price
    ${locator_point}    Set Variable    product-${product_data}[id]-point

    Wait Until Element Is Visible    locator=id:${locator_point}
    Element Text Should Be    locator=id:${locator_name}    expected=${product_data}[name]
    Element Text Should Be    locator=id:${locator_price}    expected=${product_data}[price_thb]
    Element Text Should Be    locator=id:${locator_point}   expected=${product_data}[points]