/**
 * Error Handler Middleware
 */
export const errorHandler = (err, req, res, next) => {
  console.error('Error:', err);

  const statusCode = err.statusCode || 500;
  const message = err.message || 'Internal Server Error';

  res.status(statusCode).json({
    error: message,
    status: statusCode,
    timestamp: new Date().toISOString(),
  });
};

/**
 * Validation Error Handler
 */
export const validationErrorHandler = (errors) => {
  const formattedErrors = {};
  errors.array().forEach((error) => {
    formattedErrors[error.param] = error.msg;
  });
  return formattedErrors;
};
