const Product = require('../models/Product');

const addProduct = async (req, res) => {
  const { name, pricePerUnit, quantity, unit, category, location, images } = req.body;
  const product = await Product.create({
    farmer: req.user._id,
    name,
    pricePerUnit,
    quantity,
    unit,
    category,
    images: images || [],
    location: {
      type: 'Point',
      coordinates: location.coordinates,
      address: location.address
    }
  });
  res.status(201).json(product);
};

const getProducts = async (req, res) => {
  const { category, minPrice, maxPrice, lat, lng, maxDistance } = req.query;
  let filter = { isAvailable: true };
  if (category) filter.category = category;
  if (minPrice || maxPrice) {
    filter.pricePerUnit = {};
    if (minPrice) filter.pricePerUnit.$gte = Number(minPrice);
    if (maxPrice) filter.pricePerUnit.$lte = Number(maxPrice);
  }

  let products;
  if (lat && lng) {
    products = await Product.aggregate([
      {
        $geoNear: {
          near: { type: 'Point', coordinates: [parseFloat(lng), parseFloat(lat)] },
          distanceField: 'distance',
          maxDistance: maxDistance ? parseInt(maxDistance) : 50000,
          spherical: true
        }
      },
      { $match: filter },
      { $lookup: { from: 'users', localField: 'farmer', foreignField: '_id', as: 'farmerInfo' } },
      { $unwind: '$farmerInfo' }
    ]);
  } else {
    products = await Product.find(filter).populate('farmer', 'name location farmDetails');
  }
  res.json(products);
};

const updateProduct = async (req, res) => {
  const product = await Product.findById(req.params.id);
  if (!product) return res.status(404).json({ message: 'Product not found' });
  if (product.farmer.toString() !== req.user._id.toString())
    return res.status(403).json({ message: 'Not authorized' });
  const updated = await Product.findByIdAndUpdate(req.params.id, req.body, { new: true });
  res.json(updated);
};

const deleteProduct = async (req, res) => {
  const product = await Product.findById(req.params.id);
  if (!product) return res.status(404).json({ message: 'Product not found' });
  if (product.farmer.toString() !== req.user._id.toString())
    return res.status(403).json({ message: 'Not authorized' });
  await product.deleteOne();
  res.json({ message: 'Product removed' });
};

module.exports = { addProduct, getProducts, updateProduct, deleteProduct };