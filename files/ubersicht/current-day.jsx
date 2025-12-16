export const command = `date +%A`;

export const refreshFrequency = 60000; // Update every minute

export const className = `
  @import url('https://fonts.cdnfonts.com/css/anurati');

  position: absolute;
  top: 25%;
  left: 50%;
  transform: translate(-50%, -50%);
  font-family: 'Anurati', monospace, sans-serif;
  font-size: 128px;
  color: #dcdde1;
  text-align: center;
  font-weight: normal;
  letter-spacing: 14px;
  text-transform: uppercase;
`;

export const render = ({ output }) => {
  return <div>{output}</div>;
};
