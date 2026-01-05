
-- ===================== ORDER_HEADER =====================
-- Represents a customer order (commercial agreement)
CREATE TABLE ORDER_HEADER (
    ORDER_ID            VARCHAR(20) PRIMARY KEY,
    ORDER_TYPE_ID       VARCHAR(20),       -- SALES_ORDER
    ORDER_STATUS_ID     VARCHAR(20),       -- ORDER_CREATED, ORDER_COMPLETED
    PARTY_ID            VARCHAR(20),       -- Customer
    ORDER_DATE          DATETIME,
    CURRENCY_UOM_ID     VARCHAR(10),
    GRAND_TOTAL         DECIMAL(18,2),
    EXTERNAL_ID         VARCHAR(50),       -- Shopify Order ID
    CREATED_DATE        DATETIME DEFAULT CURRENT_TIMESTAMP,
    LAST_UPDATED_DATE   DATETIME
) 

-- ===================== ORDER_ITEM =====================
-- Individual line items in an order
CREATE TABLE ORDER_ITEM (
    ORDER_ID            VARCHAR(20),
    ORDER_ITEM_SEQ_ID   VARCHAR(10),
    PRODUCT_ID          VARCHAR(20),
    ITEM_DESCRIPTION    VARCHAR(255),
    QUANTITY            DECIMAL(18,2),
    UNIT_PRICE          DECIMAL(18,2),
    STATUS_ID           VARCHAR(20),       -- ITEM_CREATED, ITEM_CANCELLED
    PRIMARY KEY (ORDER_ID, ORDER_ITEM_SEQ_ID),
    FOREIGN KEY (ORDER_ID) REFERENCES ORDER_HEADER(ORDER_ID)
) 

-- ===================== ORDER_ROLE =====================
-- Associates parties with order roles
CREATE TABLE ORDER_ROLE (
    ORDER_ID        VARCHAR(20),
    PARTY_ID        VARCHAR(20),
    ROLE_TYPE_ID    VARCHAR(20),   -- PLACING_CUSTOMER, BILL_TO_CUSTOMER
    PRIMARY KEY (ORDER_ID, PARTY_ID, ROLE_TYPE_ID),
    FOREIGN KEY (ORDER_ID) REFERENCES ORDER_HEADER(ORDER_ID)
) 

-- ===================== ORDER_ADJUSTMENT =====================
-- Discounts, taxes, shipping, promotions
CREATE TABLE ORDER_ADJUSTMENT (
    ORDER_ADJUSTMENT_ID     VARCHAR(20) PRIMARY KEY,
    ORDER_ID                VARCHAR(20),
    ORDER_ITEM_SEQ_ID       VARCHAR(10),
    ADJUSTMENT_TYPE_ID      VARCHAR(20), -- TAX, SHIPPING, DISCOUNT
    AMOUNT                  DECIMAL(18,2),
    DESCRIPTION             VARCHAR(255),
    FOREIGN KEY (ORDER_ID) REFERENCES ORDER_HEADER(ORDER_ID)
)

-- ===================== ORDER_PAYMENT_PREFERENCE =====================
-- Payment method used for the order
CREATE TABLE ORDER_PAYMENT_PREFERENCE (
    ORDER_PAYMENT_PREF_ID   VARCHAR(20) PRIMARY KEY,
    ORDER_ID                VARCHAR(20),
    PAYMENT_METHOD_TYPE_ID  VARCHAR(20), -- CREDIT_CARD, GIFT_CARD
    MAX_AMOUNT              DECIMAL(18,2),
    STATUS_ID               VARCHAR(20),
    FOREIGN KEY (ORDER_ID) REFERENCES ORDER_HEADER(ORDER_ID)
)

-- ===================== ORDER_CONTACT_MECH ===================
-- Stores contact mechanisms captured at order time

CREATE TABLE ORDER_CONTACT_MECH (
    ORDER_ID                        VARCHAR(20) NOT NULL,
    CONTACT_MECH_ID                 VARCHAR(20) NOT NULL,
    CONTACT_MECH_PURPOSE_TYPE_ID    VARCHAR(20) NOT NULL,
        -- BILLING_LOCATION, SHIPPING_LOCATION, ORDER_EMAIL, ORDER_PHONE
    PRIMARY KEY (
        ORDER_ID,
        CONTACT_MECH_PURPOSE_TYPE_ID
    ),
    FOREIGN KEY (ORDER_ID) REFERENCES ORDER_HEADER(ORDER_ID),
    FOREIGN KEY (CONTACT_MECH_ID) REFERENCES CONTACT_MECH(CONTACT_MECH_ID)
) 


-- ===================== ORDER_ATTRIBUTE =====================
-- External metadata (Shopify-specific fields)
CREATE TABLE ORDER_ATTRIBUTE (
    ORDER_ID    VARCHAR(20),
    ATTR_NAME   VARCHAR(50),
    ATTR_VALUE  VARCHAR(255),
    PRIMARY KEY (ORDER_ID, ATTR_NAME),
    FOREIGN KEY (ORDER_ID) REFERENCES ORDER_HEADER(ORDER_ID)
) 