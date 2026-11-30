# Part C – Navigation and State Management

### Q1. When using `context.go('/fav')` and then `context.go('/home')`, why does the favourite heart update? What happens in the console?

`context.go()` replaces the current route. When navigating back to Home, the Home page is recreated, so `initState()` runs again and reloads the favourite IDs.

The console displays:

```text
Home: initState
```

### Q2. When using `context.push('/fav')` and `context.pop()`, why does the favourite heart remain filled?

`context.push()` keeps the Home page in the navigation stack and opens Favourites on top of it. When `context.pop()` is called, the existing Home page is displayed without being recreated. Its local state is not automatically updated, so the heart can remain filled.

### Q3. Which behavior is correct: the updated screen or the stale copy?

The updated screen is correct because it reflects the latest favourites data. The stale copy displays outdated local state.

### Q4. How can the stale state problem be fixed? What is the disadvantage?

After returning from Favourites, reload the favourite IDs:

```dart
await context.push('/fav');

if (!mounted) return;

await _loadFavouriteIds();
```

The disadvantage is that screens need explicit refresh logic after navigation, which becomes harder to maintain as the application grows.

### Q5. What if the application had 10 screens?

Manually refreshing data between 10 screens would become difficult and repetitive. A better approach would be to separate UI from shared application state and data services, allowing screens to access the latest data without manually coordinating every refresh.

**A6 – Release APK**

I couldn't generate the release APK because I encountered a disk space issue. The C: drive did not have enough free space for Gradle to complete the build process.


<img width="1920" height="1018" alt="image" src="https://github.com/user-attachments/assets/91e82334-d221-47f4-bc5c-92d5742fec12" />
<img width="1909" height="1018" alt="image" src="https://github.com/user-attachments/assets/52bca3a4-17b8-483e-8de3-fdc5cec00a90" />
<img width="1914" height="1036" alt="image" src="https://github.com/user-attachments/assets/d5664c01-7ed7-45aa-b798-dde7e732cb2f" />
<img width="1920" height="1034" alt="image" src="https://github.com/user-attachments/assets/0468b3dc-95f6-473f-b96c-c9bf43b084d7" />
<img width="1916" height="1028" alt="image" src="https://github.com/user-attachments/assets/20884dd1-f794-43c7-a24c-a3f2c01ee965" />
<img width="1920" height="1038" alt="image" src="https://github.com/user-attachments/assets/21b788ea-cb06-490c-a286-0e9441579a52" />

