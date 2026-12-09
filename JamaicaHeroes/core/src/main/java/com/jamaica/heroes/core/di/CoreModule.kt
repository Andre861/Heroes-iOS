package com.jamaica.heroes.core.di

import android.content.Context
import com.jamaica.heroes.core.data.HeroRepository
import com.jamaica.heroes.core.data.ProgressDataStore
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object CoreModule {

    @Provides
    @Singleton
    fun provideProgressDataStore(@ApplicationContext context: Context): ProgressDataStore =
        ProgressDataStore(context)

    @Provides
    @Singleton
    fun provideHeroRepository(dataStore: ProgressDataStore): HeroRepository =
        HeroRepository(dataStore)
}
