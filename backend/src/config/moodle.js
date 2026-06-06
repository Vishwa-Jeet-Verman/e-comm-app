import axios from 'axios';

/**
 * Moodle API Configuration
 * Handles communication with Moodle LMS backend
 */

const moodleConfig = {
  baseUrl: process.env.MOODLE_BASE_URL || 'https://your-moodle-instance.com',
  apiToken: process.env.MOODLE_API_TOKEN || '',
  adminUser: process.env.MOODLE_ADMIN_USER || 'moodleadmin',
};

// Create Moodle API client
const moodleClient = axios.create({
  baseURL: `${moodleConfig.baseUrl}/webservice/rest/server.php`,
  timeout: 10000,
  params: {
    wstoken: moodleConfig.apiToken,
    moodlewsrestformat: 'json',
  },
});

/**
 * Call a Moodle web service function
 * @param {string} funcName - Moodle function name
 * @param {object} params - Function parameters
 * @returns {Promise} Response from Moodle
 */
export const callMoodleFunction = async (funcName, params = {}) => {
  try {
    const response = await moodleClient.get('/', {
      params: {
        wsfunction: funcName,
        ...params,
      },
    });

    if (response.data.exception) {
      throw new Error(`Moodle Error: ${response.data.message}`);
    }

    return response.data;
  } catch (error) {
    console.error(`Moodle API Error (${funcName}):`, error.message);
    throw error;
  }
};

/**
 * Get Moodle user by email
 * @param {string} email - User email
 * @returns {Promise} Moodle user object
 */
export const getMoodleUserByEmail = async (email) => {
  const response = await callMoodleFunction('core_user_get_users', {
    criteria: JSON.stringify([{ key: 'email', value: email }]),
  });
  return response.users && response.users.length > 0 ? response.users[0] : null;
};

/**
 * Create Moodle user
 * @param {object} userData - User data
 * @returns {Promise} Created user object
 */
export const createMoodleUser = async (userData) => {
  const response = await callMoodleFunction('core_user_create_users', {
    users: JSON.stringify([
      {
        username: userData.username,
        password: userData.password,
        firstname: userData.firstName,
        lastname: userData.lastName,
        email: userData.email,
        customfields: userData.customFields || [],
      },
    ]),
  });
  return response[0];
};

/**
 * Update Moodle user
 * @param {object} userData - Updated user data
 * @returns {Promise} Response
 */
export const updateMoodleUser = async (userData) => {
  const response = await callMoodleFunction('core_user_update_users', {
    users: JSON.stringify([userData]),
  });
  return response;
};

export default moodleConfig;
