
from sqlalchemy import (
    Column, BigInteger, String, Text, DateTime,
    Boolean, Integer, Numeric, ForeignKey,
    ForeignKeyConstraint, UniqueConstraint,
    CheckConstraint, Index, text
)
from sqlalchemy.orm import declarative_base

Base = declarative_base()


# 1. USERS
class User(Base):
    __tablename__ = "users"

    user_id = Column(BigInteger, primary_key=True)
    full_name = Column(String(100), nullable=False)
    email = Column(String(150), nullable=False)
    password_hash = Column(Text, nullable=False)
    role = Column(String(20), nullable=False)
    created_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

    __table_args__ = (
        UniqueConstraint("email", name="users_email_key"),
        CheckConstraint(
            "role IN ('buyer', 'manufacturer', 'admin')",
            name="users_role_check"
        ),
    )


# 2. MANUFACTURERS
class Manufacturer(Base):
    __tablename__ = "manufacturers"

    manufacturer_id = Column(BigInteger, primary_key=True)
    user_id = Column(
        BigInteger,
        ForeignKey("users.user_id", ondelete="CASCADE"),
        nullable=False
    )
    business_name = Column(String(150), nullable=False)
    business_description = Column(Text)
    phone = Column(String(20))
    business_address = Column(Text)
    verification_status = Column(
        String(20),
        server_default=text("'pending'")
    )

    __table_args__ = (
        UniqueConstraint(
            "user_id",
            name="manufacturers_user_id_key"
        ),
        CheckConstraint(
            "verification_status IN ('pending', 'approved', 'rejected')",
            name="manufacturers_verification_status_check"
        ),
    )


# 3. CATEGORIES
class Category(Base):
    __tablename__ = "categories"

    category_id = Column(BigInteger, primary_key=True)
    category_name = Column(String(100), nullable=False)
    description = Column(Text)

    __table_args__ = (
        UniqueConstraint(
            "category_name",
            name="categories_category_name_key"
        ),
    )


# 4. PRODUCTS
class Product(Base):
    __tablename__ = "products"

    product_id = Column(BigInteger, primary_key=True)
    manufacturer_id = Column(
        BigInteger,
        ForeignKey("manufacturers.manufacturer_id"),
        nullable=False
    )
    category_id = Column(
        BigInteger,
        ForeignKey("categories.category_id"),
        nullable=False
    )
    product_name = Column(String(150), nullable=False)
    description = Column(Text)
    price = Column(Numeric(10, 2), nullable=False)
    is_active = Column(
        Boolean,
        server_default=text("true")
    )
    created_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

    __table_args__ = (
        UniqueConstraint(
            "product_id", "manufacturer_id",
            name="uq_product_manufacturer"
        ),
        CheckConstraint(
            "price > 0",
            name="products_price_check"
        ),
        Index("idx_products_category", "category_id"),
        Index("idx_products_manufacturer", "manufacturer_id"),
    )


# 5. INVENTORY
class Inventory(Base):
    __tablename__ = "inventory"

    inventory_id = Column(BigInteger, primary_key=True)
    product_id = Column(
        BigInteger,
        ForeignKey("products.product_id"),
        nullable=False
    )
    quantity_available = Column(
        Integer,
        nullable=False,
        server_default=text("0")
    )
    updated_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

    __table_args__ = (
        UniqueConstraint(
            "product_id",
            name="inventory_product_id_key"
        ),
        CheckConstraint(
            "quantity_available >= 0",
            name="inventory_quantity_available_check"
        ),
    )


# 6. CARTS
class Cart(Base):
    __tablename__ = "carts"

    cart_id = Column(BigInteger, primary_key=True)
    user_id = Column(
        BigInteger,
        ForeignKey("users.user_id"),
        nullable=False
    )
    status = Column(
        String(20),
        server_default=text("'active'")
    )
    created_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )
    updated_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

    __table_args__ = (
        CheckConstraint(
            "status IN ('active', 'converted', 'abandoned')",
            name="carts_status_check"
        ),
        Index(
            "one_active_cart_per_buyer",
            "user_id",
            unique=True,
            postgresql_where=text("status = 'active'")
        ),
    )


# 7. CART ITEMS
class CartItem(Base):
    __tablename__ = "cart_items"

    cart_item_id = Column(BigInteger, primary_key=True)
    cart_id = Column(
        BigInteger,
        ForeignKey("carts.cart_id", ondelete="CASCADE"),
        nullable=False
    )
    product_id = Column(
        BigInteger,
        ForeignKey("products.product_id"),
        nullable=False
    )
    quantity = Column(
        Integer,
        nullable=False,
        server_default=text("1")
    )

    __table_args__ = (
        UniqueConstraint(
            "cart_id", "product_id",
            name="cart_items_cart_id_product_id_key"
        ),
        CheckConstraint(
            "quantity > 0",
            name="cart_items_quantity_check"
        ),
        Index("idx_cart_items_cart", "cart_id"),
    )


# 8. ORDERS
class Order(Base):
    __tablename__ = "orders"

    order_id = Column(BigInteger, primary_key=True)
    buyer_id = Column(
        BigInteger,
        ForeignKey("users.user_id"),
        nullable=False
    )
    total_amount = Column(Numeric(12, 2), nullable=False)
    status = Column(
        String(20),
        server_default=text("'placed'")
    )
    created_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

    __table_args__ = (
        CheckConstraint(
            "total_amount >= 0",
            name="orders_total_amount_check"
        ),
        CheckConstraint(
            "status IN ('placed', 'confirmed', 'shipped', 'delivered', 'cancelled')",
            name="orders_status_check"
        ),
        Index("idx_orders_buyer", "buyer_id"),
    )


# 9. FULFILLMENTS
class Fulfillment(Base):
    __tablename__ = "fulfillments"

    fulfillment_id = Column(BigInteger, primary_key=True)
    order_id = Column(
        BigInteger,
        ForeignKey("orders.order_id"),
        nullable=False
    )
    manufacturer_id = Column(
        BigInteger,
        ForeignKey("manufacturers.manufacturer_id"),
        nullable=False
    )
    status = Column(
        String(20),
        server_default=text("'processing'")
    )
    tracking_number = Column(String(100))
    created_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

    __table_args__ = (
        UniqueConstraint(
            "order_id", "manufacturer_id",
            name="fulfillments_order_id_manufacturer_id_key"
        ),
        UniqueConstraint(
            "order_id", "manufacturer_id", "fulfillment_id",
            name="uq_fulfillment_assignment"
        ),
        CheckConstraint(
            "status IN ('processing', 'packed', 'shipped', 'delivered', 'cancelled')",
            name="fulfillments_status_check"
        ),
        Index("idx_fulfillments_order", "order_id"),
    )


# 10. ORDER ITEMS
class OrderItem(Base):
    __tablename__ = "order_items"

    order_item_id = Column(BigInteger, primary_key=True)
    order_id = Column(
        BigInteger,
        ForeignKey("orders.order_id", ondelete="CASCADE"),
        nullable=False
    )
    product_id = Column(
        BigInteger,
        ForeignKey("products.product_id"),
        nullable=False
    )
    product_name = Column(String(150), nullable=False)
    price_at_purchase = Column(Numeric(10, 2), nullable=False)
    quantity = Column(Integer, nullable=False)
    fulfillment_id = Column(
        BigInteger,
        ForeignKey("fulfillments.fulfillment_id")
    )
    manufacturer_id = Column(BigInteger, nullable=False)

    __table_args__ = (
        UniqueConstraint(
            "order_id", "product_id",
            name="order_items_order_id_product_id_key"
        ),
        ForeignKeyConstraint(
            ["product_id", "manufacturer_id"],
            ["products.product_id", "products.manufacturer_id"],
            name="fk_order_item_product_manufacturer"
        ),
        ForeignKeyConstraint(
            ["order_id", "manufacturer_id", "fulfillment_id"],
            [
                "fulfillments.order_id",
                "fulfillments.manufacturer_id",
                "fulfillments.fulfillment_id"
            ],
            name="fk_order_item_fulfillment_assignment"
        ),
        CheckConstraint(
            "price_at_purchase > 0",
            name="order_items_price_at_purchase_check"
        ),
        CheckConstraint(
            "quantity > 0",
            name="order_items_quantity_check"
        ),
        Index("idx_order_items_order", "order_id"),
    )


# 11. PAYMENTS
class Payment(Base):
    __tablename__ = "payments"

    payment_id = Column(BigInteger, primary_key=True)
    order_id = Column(
        BigInteger,
        ForeignKey("orders.order_id"),
        nullable=False
    )
    amount = Column(Numeric(12, 2), nullable=False)
    payment_method = Column(String(30))
    payment_status = Column(
        String(20),
        server_default=text("'pending'")
    )
    transaction_reference = Column(String(150))
    created_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

    __table_args__ = (
        UniqueConstraint(
            "order_id",
            name="payments_order_id_key"
        ),
        CheckConstraint(
            "amount > 0",
            name="payments_amount_check"
        ),
        CheckConstraint(
            "payment_status IN ('pending', 'successful', 'failed', 'refunded')",
            name="payments_payment_status_check"
        ),
    )


# 12. ADDRESSES
class Address(Base):
    __tablename__ = "addresses"

    address_id = Column(BigInteger, primary_key=True)
    user_id = Column(
        BigInteger,
        ForeignKey("users.user_id", ondelete="CASCADE"),
        nullable=False
    )
    recipient_name = Column(String(100), nullable=False)
    phone = Column(String(20), nullable=False)
    address_line = Column(Text, nullable=False)
    city = Column(String(100), nullable=False)
    state = Column(String(100), nullable=False)
    postal_code = Column(String(15), nullable=False)
    country = Column(
        String(100),
        server_default=text("'India'")
    )
    address_type = Column(
        String(20),
        server_default=text("'home'")
    )
    is_default = Column(
        Boolean,
        server_default=text("false")
    )
    created_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

    __table_args__ = (
        CheckConstraint(
            "address_type IN ('home', 'office', 'other')",
            name="addresses_address_type_check"
        ),
        Index(
            "one_default_address_per_user",
            "user_id",
            unique=True,
            postgresql_where=text("is_default = true")
        ),
    )


# 13. ORDER DELIVERY ADDRESSES
class OrderDeliveryAddress(Base):
    __tablename__ = "order_delivery_addresses"

    order_id = Column(
        BigInteger,
        ForeignKey("orders.order_id", ondelete="CASCADE"),
        primary_key=True
    )
    source_address_id = Column(
        BigInteger,
        ForeignKey("addresses.address_id", ondelete="SET NULL")
    )
    recipient_name = Column(String(100), nullable=False)
    phone = Column(String(20), nullable=False)
    address_line = Column(Text, nullable=False)
    city = Column(String(100), nullable=False)
    state = Column(String(100), nullable=False)
    postal_code = Column(String(15), nullable=False)
    country = Column(String(100), nullable=False)
    created_at = Column(
        DateTime(timezone=True),
        server_default=text("CURRENT_TIMESTAMP")
    )

