import preferences from '@ohos.data.preferences';
import { Account } from '../models/Account';

/**
 * 数据存储管理器
 */
export class StorageManager {
  private static readonly PREFERENCES_NAME = 'authenticator_data';
  private static readonly KEY_ACCOUNTS = 'accounts';
  private static dataPreferences: preferences.Preferences | null = null;

  /**
   * 初始化存储
   */
  static async init(context: Context): Promise<void> {
    try {
      StorageManager.dataPreferences = await preferences.getPreferences(context, StorageManager.PREFERENCES_NAME);
    } catch (error) {
      console.error('StorageManager init error:', error);
    }
  }

  /**
   * 保存所有账户
   */
  static async saveAccounts(accounts: Account[]): Promise<void> {
    if (!StorageManager.dataPreferences) {
      console.error('StorageManager not initialized');
      return;
    }

    try {
      const jsonString = JSON.stringify(accounts);
      await StorageManager.dataPreferences.put(StorageManager.KEY_ACCOUNTS, jsonString);
      await StorageManager.dataPreferences.flush();
    } catch (error) {
      console.error('Save accounts error:', error);
    }
  }

  /**
   * 加载所有账户
   */
  static async loadAccounts(): Promise<Account[]> {
    if (!StorageManager.dataPreferences) {
      console.error('StorageManager not initialized');
      return [];
    }

    try {
      const jsonString = await StorageManager.dataPreferences.get(StorageManager.KEY_ACCOUNTS, '[]') as string;
      const accountsData: Account[] = JSON.parse(jsonString) as Account[];
      
      return accountsData.map((data: Account) => {
        return new Account(
          data.id,
          data.issuer,
          data.accountName,
          data.secret,
          data.digits,
          data.period,
          data.algorithm,
          data.type
        );
      });
    } catch (error) {
      console.error('Load accounts error:', error);
      return [];
    }
  }

  /**
   * 添加账户
   */
  static async addAccount(account: Account): Promise<void> {
    const accounts = await StorageManager.loadAccounts();
    accounts.push(account);
    await StorageManager.saveAccounts(accounts);
  }

  /**
   * 删除账户
   */
  static async deleteAccount(accountId: string): Promise<void> {
    const accounts = await StorageManager.loadAccounts();
    const filteredAccounts = accounts.filter(acc => acc.id !== accountId);
    await StorageManager.saveAccounts(filteredAccounts);
  }

  /**
   * 更新账户
   */
  static async updateAccount(account: Account): Promise<void> {
    const accounts = await StorageManager.loadAccounts();
    const index = accounts.findIndex(acc => acc.id === account.id);
    if (index !== -1) {
      accounts[index] = account;
      await StorageManager.saveAccounts(accounts);
    }
  }
}
