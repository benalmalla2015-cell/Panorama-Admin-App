// Add test data to Firestore via REST API
const fetch = require('node-fetch');

const projectId = 'yanabieperfumes-cc2b2';
const apiKey = 'AIzaSyDRR7LqYv8x4oO5tSkXDS24H_mAYJaWYo8';

async function addDocument(collection, data) {
  const response = await fetch(
    `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents/${collection}?key=${apiKey}`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields: convertToFirestoreFormat(data) })
    }
  );
  const result = await response.json();
  return result.name.split('/').pop();
}

function convertToFirestoreFormat(data) {
  const fields = {};
  for (const [key, value] of Object.entries(data)) {
    if (typeof value === 'string') {
      fields[key] = { stringValue: value };
    } else if (typeof value === 'number') {
      fields[key] = { doubleValue: value };
    } else if (Array.isArray(value)) {
      fields[key] = { arrayValue: { values: value.map(item => convertToFirestoreFormat(item)) } };
    } else if (typeof value === 'object' && value !== null) {
      fields[key] = { mapValue: { fields: convertToFirestoreFormat(value) } };
    }
  }
  return fields;
}

async function main() {
  try {
    console.log('Adding test tour...');
    const tourId = await addDocument('panorama', {
      title: 'متجر تجريبي',
      titleEnglish: 'Test Store',
      image: 'https://images.unsplash.com/photo-1554080353-a576cf803bda'
    });
    console.log('Tour ID:', tourId);

    console.log('Adding scene 1...');
    const scene1Id = await addDocument(`panorama/${tourId}/panoramas`, {
      image: 'https://images.unsplash.com/photo-1554080353-a576cf803bda',
      hotspots: [
        { action: 'navigate', latitude: 0.0, longitude: 0.0, target: '' },
        { action: 'product', latitude: 10.0, longitude: 20.0, productId: 1, productName: 'عطر تجريبي 1' },
        { action: 'product', latitude: -10.0, longitude: -20.0, productId: 2, productName: 'عطر تجريبي 2' }
      ]
    });
    console.log('Scene 1 ID:', scene1Id);

    console.log('Adding scene 2...');
    const scene2Id = await addDocument(`panorama/${tourId}/panoramas`, {
      image: 'https://images.unsplash.com/photo-1441986300917-64674bd600d8',
      hotspots: [
        { action: 'navigate', latitude: 0.0, longitude: 0.0, target: scene1Id }
      ]
    });
    console.log('Scene 2 ID:', scene2Id);

    console.log('Updating scene 1 with scene 2 target...');
    await fetch(
      `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents/panorama/${tourId}/panoramas/${scene1Id}?key=${apiKey}`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: convertToFirestoreFormat({
            image: 'https://images.unsplash.com/photo-1554080353-a576cf803bda',
            hotspots: [
              { action: 'navigate', latitude: 0.0, longitude: 0.0, target: scene2Id },
              { action: 'product', latitude: 10.0, longitude: 20.0, productId: 1, productName: 'عطر تجريبي 1' },
              { action: 'product', latitude: -10.0, longitude: -20.0, productId: 2, productName: 'عطر تجريبي 2' }
            ]
          })
        })
      }
    );

    console.log('✅ Test data added successfully!');
    console.log('Tour ID:', tourId);
    console.log('Scene 1 ID:', scene1Id);
    console.log('Scene 2 ID:', scene2Id);
  } catch (error) {
    console.error('Error:', error);
  }
}

main();
