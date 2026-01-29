# Image Management & Upload Flow Documentation

Complete documentation of image handling across Admin UI, Commerce-API, and Doc-API microservice with integration recommendations.

## Current Architecture Overview

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│  Admin UI   │────────▶│ Commerce-API │────────▶│   Storage   │
│  (React)    │         │  /attachments│         │  (Mock/S3)  │
└─────────────┘         └──────────────┘         └─────────────┘
                               │
                               │ (Potential)
                               ▼
                        ┌──────────────┐
                        │   Doc-API    │
                        │ (Microservice)│
                        └──────────────┘
```

---

## 1. Admin UI Image Upload Flow

### Component: `uploader.tsx`

**Location**: `/ui/admin/src/components/common/uploader.tsx`

**Key Features**:
- **Drag & Drop**: Uses `react-dropzone` for file selection
- **Multiple Upload**: Supports single or multiple files
- **File Type Validation**: Images by default, configurable for other types
- **Preview**: Shows thumbnails for images, icons for other files
- **Error Handling**: File size and type validation

**Upload Process**:
```typescript
// 1. User drops/selects files
onDrop: async (acceptedFiles) => {
  // 2. Call upload mutation
  upload(acceptedFiles, {
    onSuccess: (data) => {
      // 3. Merge with existing files
      // 4. Call onChange callback with new data
    }
  });
}
```

**Data Flow**:
```typescript
// Admin UI sends FormData
FormData {
  'attachment[]': File,
  'attachment[]': File,
  ...
}

// Expects response:
[
  {
    id: '883',
    original: 'https://s3.../image.png',
    thumbnail: 'https://s3.../image-thumb.jpg'
  }
]
```

### Upload Client

**Location**: `/ui/admin/src/data/client/upload.ts`

```typescript
uploadClient.upload(files) => {
  // Creates FormData with 'attachment[]' field
  // POSTs to API_ENDPOINTS.ATTACHMENTS
  // Returns Attachment[]
}
```

**API Endpoint**: `POST /attachments`

---

## 2. Commerce-API Upload Endpoint

### Current Implementation (MOCK DATA)

**Location**: `/services/commerce-api/src/uploads/uploads.controller.ts`

```typescript
@Controller('attachments')
export class UploadsController {
  @Post()
  @UseInterceptors(FilesInterceptor('attachment[]'))
  uploadFile(@UploadedFiles() attachment: Array<any>) {
    console.log(attachment); // Files received but not processed
    
    // ⚠️ RETURNS HARDCODED MOCK DATA
    return [{
      id: '883',
      original: 'https://pickbazarlaravel.s3.ap-southeast-1.amazonaws.com/...',
      thumbnail: 'https://pickbazarlaravel.s3.ap-southeast-1.amazonaws.com/...'
    }];
  }
}
```

**Current Status**: 
- ✅ Receives files correctly
- ❌ Does NOT actually store files
- ❌ Returns hardcoded S3 URLs
- ❌ No database persistence

**Service**: Empty placeholder methods

---

## 3. Doc-API Microservice

### Overview

**Location**: `/services/doc-api/`

**Technology Stack**:
- Node.js/TypeScript
- NoSQL database (MongoDB likely)
- Document/file management focused

**Current State**: 
- Exists as separate microservice
- No upload endpoints found in initial scan
- Designed for document management

---

## Integration Recommendations

### Option 1: Direct Doc-API Integration (RECOMMENDED ⭐)

**Architecture**:
```
Admin UI ──────▶ Doc-API ──────▶ S3/Storage
                    │
                    ▼
                 MongoDB
                    │
                    ▼
Commerce-API ◀─── Doc-API (Read)
```

**Pros**:
- ✅ Separation of concerns (Doc-API handles all file operations)
- ✅ Centralized file management
- ✅ Reusable across multiple services
- ✅ Dedicated metadata storage in MongoDB
- ✅ Can implement advanced features (thumbnails, compression, CDN)

**Cons**:
- ⚠️ Requires CORS configuration
- ⚠️ Admin UI needs to know Doc-API URL
- ⚠️ Additional network hop

**Implementation Steps**:
1. Add upload endpoint to Doc-API
2. Configure CORS for admin domain
3. Update admin UI to call Doc-API directly
4. Commerce-API reads from Doc-API when needed

---

### Option 2: Commerce-API Proxy Pattern

**Architecture**:
```
Admin UI ──────▶ Commerce-API ──────▶ Doc-API ──────▶ S3/Storage
                                          │
                                          ▼
                                       MongoDB
```

**Pros**:
- ✅ Single API endpoint for admin UI
- ✅ Commerce-API controls access/permissions
- ✅ Easier authentication flow
- ✅ No CORS issues

**Cons**:
- ⚠️ Commerce-API becomes proxy (extra latency)
- ⚠️ File data passes through two services
- ⚠️ More complex error handling

**Implementation Steps**:
1. Add upload endpoint to Doc-API
2. Commerce-API proxies upload requests to Doc-API
3. Commerce-API forwards responses back to admin
4. Maintain current admin UI code

---

### Option 3: Commerce-API Direct Storage (NOT RECOMMENDED)

**Architecture**:
```
Admin UI ──────▶ Commerce-API ──────▶ S3/Storage
                       │
                       ▼
                   PostgreSQL
```

**Pros**:
- ✅ Simple architecture
- ✅ No additional services

**Cons**:
- ❌ Violates microservice principles
- ❌ Duplicates file management logic
- ❌ PostgreSQL not ideal for file metadata
- ❌ Doc-API becomes unused

---

## Recommended Implementation: Option 1 (Direct Doc-API)

### Phase 1: Doc-API Enhancement

**1. Add Upload Endpoint**
```typescript
// doc-api/app/routes/upload.ts
@Post('/upload')
@UseInterceptors(FilesInterceptor('attachment[]'))
async uploadFiles(@UploadedFiles() files: Array<Express.Multer.File>) {
  // 1. Upload to S3
  // 2. Generate thumbnails
  // 3. Store metadata in MongoDB
  // 4. Return attachment objects
}
```

**2. MongoDB Schema**
```typescript
{
  _id: ObjectId,
  original_url: string,
  thumbnail_url: string,
  filename: string,
  mimetype: string,
  size: number,
  uploaded_by: string,
  tenant_id: string,
  created_at: Date
}
```

**3. S3 Integration**
```typescript
// Use AWS SDK or MinIO
await s3.upload({
  Bucket: 'zone4food-uploads',
  Key: `${tenantId}/${uuid}-${filename}`,
  Body: file.buffer
});
```

### Phase 2: Admin UI Update

**Update API Endpoint**
```typescript
// admin/src/data/client/api-endpoints.ts
export const API_ENDPOINTS = {
  ATTACHMENTS: process.env.NEXT_PUBLIC_DOC_API_URL + '/upload',
  // or keep as '/attachments' if using proxy
};
```

**Add Doc-API Client** (if direct)
```typescript
// admin/src/data/client/doc-api-client.ts
export const docApiClient = new HttpClient(
  process.env.NEXT_PUBLIC_DOC_API_URL
);
```

### Phase 3: Commerce-API Integration

**Read from Doc-API**
```typescript
// commerce-api/src/uploads/uploads.service.ts
async getAttachment(id: string) {
  const response = await axios.get(`${DOC_API_URL}/attachments/${id}`);
  return response.data;
}
```

---

## Environment Variables

### Admin UI
```env
NEXT_PUBLIC_DOC_API_URL=http://localhost:3002
NEXT_PUBLIC_COMMERCE_API_URL=http://localhost:3001
```

### Commerce-API
```env
DOC_API_URL=http://doc-api:3002
DOC_API_KEY=secret-key
```

### Doc-API
```env
AWS_S3_BUCKET=zone4food-uploads
AWS_ACCESS_KEY_ID=xxx
AWS_SECRET_ACCESS_KEY=xxx
AWS_REGION=ap-southeast-1
MONGODB_URI=mongodb://localhost:27017/doc-api
```

---

## Migration Path

### Step 1: Implement Doc-API Upload (1-2 days)
- Add upload endpoint
- Integrate S3/MinIO
- Add MongoDB schema
- Test with Postman

### Step 2: Update Admin UI (1 day)
- Point to Doc-API
- Test upload flow
- Handle errors

### Step 3: Update Commerce-API (1 day)
- Add Doc-API client
- Replace mock data
- Update product/shop entities

### Step 4: Testing & Deployment (1 day)
- Integration tests
- Load testing
- Deploy to staging

---

## Best Practices

### Security
- ✅ Validate file types (whitelist)
- ✅ Limit file sizes (10MB default)
- ✅ Scan for malware
- ✅ Use signed URLs for S3
- ✅ Implement rate limiting

### Performance
- ✅ Generate thumbnails asynchronously
- ✅ Use CDN for serving images
- ✅ Implement caching headers
- ✅ Compress images before upload

### Scalability
- ✅ Use S3 multipart upload for large files
- ✅ Implement upload progress tracking
- ✅ Queue thumbnail generation
- ✅ Shard MongoDB by tenant_id

---

## API Contracts

### Upload Request
```typescript
POST /upload
Content-Type: multipart/form-data

FormData {
  'attachment[]': File
}
```

### Upload Response
```typescript
[
  {
    id: string,
    original: string,      // Full-size URL
    thumbnail: string,     // Thumbnail URL
    filename: string,
    size: number,
    mimetype: string
  }
]
```

### Get Attachment
```typescript
GET /attachments/:id

Response: {
  id: string,
  original: string,
  thumbnail: string,
  metadata: {...}
}
```

---

## Summary

**Current State**:
- Admin UI: ✅ Working upload component
- Commerce-API: ⚠️ Mock data only
- Doc-API: ❓ Not integrated

**Recommended Approach**: **Direct Doc-API Integration (Option 1)**

**Next Steps**:
1. Enhance Doc-API with upload endpoint
2. Integrate S3/MinIO storage
3. Update admin UI to use Doc-API
4. Update commerce-API to read from Doc-API

**Timeline**: ~4-5 days for full implementation

**Benefits**:
- Centralized file management
- Scalable architecture
- Reusable across services
- Best practice microservice pattern
