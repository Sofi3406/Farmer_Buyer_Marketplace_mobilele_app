const Order = require('../models/Order');
const Product = require('../models/Product');

const createOrder = async (req, res) => {
  const { items, deliveryAddress } = req.body;
  let total = 0;
  let productsForOrder = [];
  let farmerId = null;

  for (let item of items) {
    const product = await Product.findById(item.productId);
    if (!product || product.quantity < item.quantity) {
      return res.status(400).json({ message: `Insufficient stock for ${product?.name || 'product'}` });
    }
    total += product.pricePerUnit * item.quantity;
    productsForOrder.push({
      product: product._id,
      quantity: item.quantity,
      priceAtOrder: product.pricePerUnit
    });
    farmerId = product.farmer;
    // reduce quantity
    product.quantity -= item.quantity;
    if (product.quantity === 0) product.isAvailable = false;
    await product.save();
  }

  const order = await Order.create({
    buyer: req.user._id,
    farmer: farmerId,
    products: productsForOrder,
    totalAmount: total,
    deliveryAddress
  });

  // Emit socket event for real-time notification
  const io = req.app.get('io');
  io.to(farmerId.toString()).emit('newOrder', order);

  res.status(201).json(order);
};

const updateOrderStatus = async (req, res) => {
  const order = await Order.findById(req.params.id);
  if (!order) return res.status(404).json({ message: 'Order not found' });
  if (req.user.role === 'farmer' && order.farmer.toString() !== req.user._id.toString())
    return res.status(403).json({ message: 'Not authorized' });
  if (req.user.role === 'buyer' && order.buyer.toString() !== req.user._id.toString())
    return res.status(403).json({ message: 'Not authorized' });
  order.status = req.body.status;
  await order.save();

  const io = req.app.get('io');
  io.to(order.buyer.toString()).emit('orderUpdated', order);
  res.json(order);
};

const getMyOrders = async (req, res) => {
  let orders;
  if (req.user.role === 'farmer') {
    orders = await Order.find({ farmer: req.user._id }).populate('buyer products.product');
  } else {
    orders = await Order.find({ buyer: req.user._id }).populate('farmer products.product');
  }
  res.json(orders);
};

module.exports = { createOrder, updateOrderStatus, getMyOrders };