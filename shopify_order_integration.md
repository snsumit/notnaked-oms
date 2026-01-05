# Shopify Order Integration – OMS (UDM / OFBiz)

## Purpose

This document describes the pseudo-code for:
- Retrieving orders from the Shopify Order API
- Parsing the Shopify order response
- Persisting the data into an OMS designed using the UDM / OFBiz Order model


## 1. Retrieve Orders from Shopify API

```pseudo

function processShopifyOrders(orderList):

    for each orderJson in orderList:
        beginTransaction()

        try:
            orderId = upsertOrderHeader(orderJson)
            upsertOrderRole(orderId, orderJson)
            upsertOrderContactMech(orderId, orderJson)
            upsertOrderItems(orderId, orderJson)
            upsertOrderAdjustments(orderId, orderJson)
            upsertOrderPaymentPreference(orderId, orderJson)

            commitTransaction()

        catch Exception e:
            rollbackTransaction()
            logError("Failed to process Shopify Order ID: " + orderJson.id)

function upsertOrderHeader(orderJson):

    existingOrder = find ORDER_HEADER where EXTERNAL_ID = orderJson.id

    if not exists:
        orderId = generateOrderId()

        insert ORDER_HEADER {
            ORDER_ID        = orderId
            EXTERNAL_ID     = orderJson.id
            ORDER_DATE      = orderJson.created_at
            STATUS_ID       = mapFinancialStatus(orderJson.financial_status)
            CURRENCY_UOM_ID = orderJson.currency
            GRAND_TOTAL     = orderJson.total_price
            SUB_TOTAL       = orderJson.subtotal_price
            TAX_TOTAL       = orderJson.total_tax
        }
    else:
        orderId = existingOrder.ORDER_ID

    return orderId

function upsertOrderRole(orderId, orderJson):

    customerPartyId = resolveOrCreateCustomerParty(orderJson.customer)

    if not exists ORDER_ROLE(orderId, customerPartyId, "PLACING_CUSTOMER"):
        insert ORDER_ROLE {
            ORDER_ID     = orderId
            PARTY_ID     = customerPartyId
            ROLE_TYPE_ID = "PLACING_CUSTOMER"
        }

function upsertOrderContactMech(orderId, orderJson):

    if orderJson.billing_address exists:
        billingCmId = createPostalAddress(orderJson.billing_address)
        insertOrderContact(orderId, billingCmId, "BILLING_LOCATION")

    if orderJson.shipping_address exists:
        shippingCmId = createPostalAddress(orderJson.shipping_address)
        insertOrderContact(orderId, shippingCmId, "SHIPPING_LOCATION")

    if orderJson.email exists:
        emailCmId = createEmailContactMech(orderJson.email)
        insertOrderContact(orderId, emailCmId, "ORDER_EMAIL")

function insertOrderContact(orderId, contactMechId, purposeType):

    if not exists ORDER_CONTACT_MECH(orderId, purposeType):
        insert ORDER_CONTACT_MECH {
            ORDER_ID                     = orderId
            CONTACT_MECH_ID              = contactMechId
            CONTACT_MECH_PURPOSE_TYPE_ID = purposeType
        }

function upsertOrderItems(orderId, orderJson):

    for each lineItem in orderJson.line_items:

        insert ORDER_ITEM {
            ORDER_ID           = orderId
            ORDER_ITEM_SEQ_ID  = generateSequence()
            PRODUCT_ID         = resolveProduct(lineItem.variant_id)
            SKU                = lineItem.sku
            ITEM_DESCRIPTION   = lineItem.name
            QUANTITY           = lineItem.quantity
            UNIT_PRICE         = lineItem.price
            STATUS_ID          = "ITEM_CREATED"
        }

function upsertOrderAdjustments(orderId, orderJson):

    for each shippingLine in orderJson.shipping_lines:
        if shippingLine.price > 0:
            insert ORDER_ADJUSTMENT {
                ORDER_ID                 = orderId
                ORDER_ADJUSTMENT_TYPE_ID = "SHIPPING_CHARGE"
                AMOUNT                   = shippingLine.price
            }

    for each lineItem in orderJson.line_items:
        for each taxLine in lineItem.tax_lines:
            if taxLine.price > 0:
                insert ORDER_ADJUSTMENT {
                    ORDER_ID                 = orderId
                    ORDER_ADJUSTMENT_TYPE_ID = "SALES_TAX"
                    AMOUNT                   = taxLine.price
                }

function upsertOrderPaymentPreference(orderId, orderJson):

    paymentGateway = orderJson.payment_gateway_names[0]

    if not exists ORDER_PAYMENT_PREFERENCE(orderId):
        insert ORDER_PAYMENT_PREFERENCE {
            ORDER_ID                = orderId
            PAYMENT_METHOD_TYPE_ID  = mapPaymentGateway(paymentGateway)
            STATUS_ID               = mapFinancialStatus(orderJson.financial_status)
            MAX_AMOUNT              = orderJson.total_price
        }

```


