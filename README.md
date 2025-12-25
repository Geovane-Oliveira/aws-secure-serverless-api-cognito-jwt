```markdown
# Securing Serverless APIs with Amazon Cognito and API Gateway JWT Authorizers

This repository contains the reference implementation used in the article:

👉 [Securing Serverless APIs with Amazon Cognito and API Gateway JWT Authorizers](https://dev.to/geovane_oliveira/securing-serverless-apis-with-amazon-cognito-and-api-gateway-jwt-authorizers-5819)

The goal of this project is to demonstrate how to secure an API Gateway HTTP API using Amazon Cognito User Pools and the native JWT Authorizer, without Lambda Authorizers or custom authentication logic.

All authentication and token validation are handled by managed AWS services, allowing the Lambda backend to focus exclusively on business logic.
```

## Architecture

The architecture follows a simple and production-ready pattern:

1. The client authenticates with Amazon Cognito and receives JWT tokens.
2. API Gateway validates the JWT using a native JWT Authorizer.
3. Only valid requests reach the Lambda backend.
4. Lambda consumes the already validated JWT claims.
5. CloudWatch Logs provide observability.

## Repository Structure

```
.
├── architecture/
│   └── architecture-diagram.png
│
├── lambda/
│   └── secure-api-backend.py
│
├── postman/
│   └── aws-secure-api-jwt.postman_collection.json
│
├── cloudshell/
│   └── confirm-user.sh
│
└── README.md
```

## Prerequisites

- AWS account
- Amazon Cognito User Pool
- Cognito App Client (without client secret)
- API Gateway HTTP API
- AWS Lambda
- AWS CLI or AWS CloudShell
- Postman

## Step-by-Step Usage

### 1. Create the Cognito User Pool and App Client

In the AWS Console:

- Create a Cognito User Pool
- Enable `USER_PASSWORD_AUTH`
- Disable Client Secret
- Use email as a sign-in alias
- Create an App Client associated with this User Pool.

### 2. Create and Confirm a Test User

Create a test user in the User Pool.

If the user remains in `FORCE_CHANGE_PASSWORD` or `UNCONFIRMED` state, confirm it using AWS CloudShell.

Example command:

```bash
aws cognito-idp admin-confirm-sign-up \
  --user-pool-id <USER_POOL_ID> \
  --username <USERNAME>
```

This step is required so the user can authenticate using the password flow.

### 3. Authenticate with Cognito using Postman

Import the Postman collection from:

`postman/aws-secure-api-jwt.postman_collection.json`

In Postman:

- Open the request `Cognito - InitiateAuth (USER_PASSWORD_AUTH)`
- Replace the placeholders:
  - `<CLIENT_ID>`
  - `<USERNAME>`
  - `<PASSWORD>`
- Send the request

If authentication succeeds, Cognito returns:

- AccessToken
- IdToken
- RefreshToken

Copy the `IdToken` or `AccessToken` for the next steps.

### 4. Configure the API Gateway JWT Authorizer

In API Gateway (HTTP API):

- Create a JWT Authorizer
- Set:
  - `Issuer`: Cognito User Pool issuer URL
  - `Audience`: Cognito App Client ID
  - `Identity source`: Authorization header
- Attach the authorizer to the protected route (for example, `/secure`).

### 5. Deploy the Lambda Backend

The Lambda backend does not perform authentication or token validation. It simply consumes the JWT claims provided by API Gateway.

The reference implementation is available at:

`lambda/secure-api-backend.py`

JWT claims are accessible at:

```
event.requestContext.authorizer.jwt.claims
```

### 6. Test Authorization Scenarios

Using Postman, test the following requests:

#### No Token

- **Expected result**: 401 Unauthorized

#### Invalid Token

- **Expected result**: 401 Unauthorized

#### Valid Token

- **Header**:
  ```
  Authorization: Bearer <VALID_TOKEN>
  ```

- **Expected result**: 200 OK
  - Lambda is invoked and returns user claims.
  - CloudWatch Logs confirm that the Lambda function is only executed for valid tokens.

## Why This Approach

- **No Lambda Authorizers**
- **No custom JWT validation logic**
- **No secrets stored in code**
- **Clear separation of responsibilities**
- **Scales automatically**
- **Low operational overhead**

API Gateway enforces the security boundary, and Lambda remains simple and focused.

## Disclaimer

This repository is provided for educational purposes only.

Before using this pattern in production, review:

- Token scopes
- Least-privilege IAM policies
- Logging strategy
- Monitoring and alerting

## Related Article
For the complete walkthrough and explanation, read the article:
👉 https://dev.to/geovane_oliveira/securing-serverless-apis-with-amazon-cognito-and-api-gateway-jwt-authorizers-5819
```