const express = require('express');
const cors = require('cors');
const app = express();
const port = process.env.PORT || 8080;  // Use PORT environment variable

// Enable CORS
app.use(cors());

// Handle GET request
app.get('/', (req, res) => {
  res.json({ message: 'Hello Cloud!' });
});

// Start the server
app.listen(port, () => {
  console.log(`Server running on port ${port}`);
});
